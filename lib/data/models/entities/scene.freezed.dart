// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'scene.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ScenePaths {

 String? get screenshot; String? get preview; String? get webp; String? get vtt; String? get sprite; String? get stream; String? get funscript; String? get interactiveHeatmap; String? get caption;
/// Create a copy of ScenePaths
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScenePathsCopyWith<ScenePaths> get copyWith => _$ScenePathsCopyWithImpl<ScenePaths>(this as ScenePaths, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ScenePaths;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ScenePaths&&(identical(other.screenshot, _this.screenshot) || other.screenshot == _this.screenshot)&&(identical(other.preview, _this.preview) || other.preview == _this.preview)&&(identical(other.webp, _this.webp) || other.webp == _this.webp)&&(identical(other.vtt, _this.vtt) || other.vtt == _this.vtt)&&(identical(other.sprite, _this.sprite) || other.sprite == _this.sprite)&&(identical(other.stream, _this.stream) || other.stream == _this.stream)&&(identical(other.funscript, _this.funscript) || other.funscript == _this.funscript)&&(identical(other.interactiveHeatmap, _this.interactiveHeatmap) || other.interactiveHeatmap == _this.interactiveHeatmap)&&(identical(other.caption, _this.caption) || other.caption == _this.caption));
}


@override
int get hashCode {
  final _this = this as ScenePaths;
  return Object.hash(runtimeType,_this.screenshot,_this.preview,_this.webp,_this.vtt,_this.sprite,_this.stream,_this.funscript,_this.interactiveHeatmap,_this.caption);
}

@override
String toString() {
  final _this = this as ScenePaths;
  return 'ScenePaths(screenshot: ${_this.screenshot}, preview: ${_this.preview}, webp: ${_this.webp}, vtt: ${_this.vtt}, sprite: ${_this.sprite}, stream: ${_this.stream}, funscript: ${_this.funscript}, interactiveHeatmap: ${_this.interactiveHeatmap}, caption: ${_this.caption})';
}


}

/// @nodoc
abstract mixin class $ScenePathsCopyWith<$Res>  {
  factory $ScenePathsCopyWith(ScenePaths value, $Res Function(ScenePaths) _then) = _$ScenePathsCopyWithImpl;
@useResult
$Res call({
 String? screenshot, String? preview, String? webp, String? vtt, String? sprite, String? stream, String? funscript, String? interactiveHeatmap, String? caption
});




}
/// @nodoc
class _$ScenePathsCopyWithImpl<$Res>
    implements $ScenePathsCopyWith<$Res> {
  _$ScenePathsCopyWithImpl(this._self, this._then);

  final ScenePaths _self;
  final $Res Function(ScenePaths) _then;

/// Create a copy of ScenePaths
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? screenshot = freezed,Object? preview = freezed,Object? webp = freezed,Object? vtt = freezed,Object? sprite = freezed,Object? stream = freezed,Object? funscript = freezed,Object? interactiveHeatmap = freezed,Object? caption = freezed,}) {
  return _then(ScenePaths(
screenshot: freezed == screenshot ? _self.screenshot : screenshot // ignore: cast_nullable_to_non_nullable
as String?,preview: freezed == preview ? _self.preview : preview // ignore: cast_nullable_to_non_nullable
as String?,webp: freezed == webp ? _self.webp : webp // ignore: cast_nullable_to_non_nullable
as String?,vtt: freezed == vtt ? _self.vtt : vtt // ignore: cast_nullable_to_non_nullable
as String?,sprite: freezed == sprite ? _self.sprite : sprite // ignore: cast_nullable_to_non_nullable
as String?,stream: freezed == stream ? _self.stream : stream // ignore: cast_nullable_to_non_nullable
as String?,funscript: freezed == funscript ? _self.funscript : funscript // ignore: cast_nullable_to_non_nullable
as String?,interactiveHeatmap: freezed == interactiveHeatmap ? _self.interactiveHeatmap : interactiveHeatmap // ignore: cast_nullable_to_non_nullable
as String?,caption: freezed == caption ? _self.caption : caption // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ScenePaths].
extension ScenePathsPatterns on ScenePaths {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ScenePaths value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ScenePaths() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ScenePaths value)  $default,){
final _that = this;
switch (_that) {
case _ScenePaths():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ScenePaths value)?  $default,){
final _that = this;
switch (_that) {
case _ScenePaths() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? screenshot,  String? preview,  String? webp,  String? vtt,  String? sprite,  String? stream,  String? funscript,  String? interactiveHeatmap,  String? caption)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ScenePaths() when $default != null:
return $default(_that.screenshot,_that.preview,_that.webp,_that.vtt,_that.sprite,_that.stream,_that.funscript,_that.interactiveHeatmap,_that.caption);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? screenshot,  String? preview,  String? webp,  String? vtt,  String? sprite,  String? stream,  String? funscript,  String? interactiveHeatmap,  String? caption)  $default,) {final _that = this;
switch (_that) {
case _ScenePaths():
return $default(_that.screenshot,_that.preview,_that.webp,_that.vtt,_that.sprite,_that.stream,_that.funscript,_that.interactiveHeatmap,_that.caption);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? screenshot,  String? preview,  String? webp,  String? vtt,  String? sprite,  String? stream,  String? funscript,  String? interactiveHeatmap,  String? caption)?  $default,) {final _that = this;
switch (_that) {
case _ScenePaths() when $default != null:
return $default(_that.screenshot,_that.preview,_that.webp,_that.vtt,_that.sprite,_that.stream,_that.funscript,_that.interactiveHeatmap,_that.caption);case _:
  return null;

}
}

}

/// @nodoc


class _ScenePaths implements ScenePaths {
  const _ScenePaths({this.screenshot, this.preview, this.webp, this.vtt, this.sprite, this.stream, this.funscript, this.interactiveHeatmap, this.caption});
  

@override final  String? screenshot;
@override final  String? preview;
@override final  String? webp;
@override final  String? vtt;
@override final  String? sprite;
@override final  String? stream;
@override final  String? funscript;
@override final  String? interactiveHeatmap;
@override final  String? caption;

/// Create a copy of ScenePaths
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ScenePathsCopyWith<_ScenePaths> get copyWith => __$ScenePathsCopyWithImpl<_ScenePaths>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ScenePaths&&(identical(other.screenshot, screenshot) || other.screenshot == screenshot)&&(identical(other.preview, preview) || other.preview == preview)&&(identical(other.webp, webp) || other.webp == webp)&&(identical(other.vtt, vtt) || other.vtt == vtt)&&(identical(other.sprite, sprite) || other.sprite == sprite)&&(identical(other.stream, stream) || other.stream == stream)&&(identical(other.funscript, funscript) || other.funscript == funscript)&&(identical(other.interactiveHeatmap, interactiveHeatmap) || other.interactiveHeatmap == interactiveHeatmap)&&(identical(other.caption, caption) || other.caption == caption));
}


@override
int get hashCode {
    return Object.hash(runtimeType,screenshot,preview,webp,vtt,sprite,stream,funscript,interactiveHeatmap,caption);
}

@override
String toString() {
    return 'ScenePaths(screenshot: $screenshot, preview: $preview, webp: $webp, vtt: $vtt, sprite: $sprite, stream: $stream, funscript: $funscript, interactiveHeatmap: $interactiveHeatmap, caption: $caption)';
}


}

/// @nodoc
abstract mixin class _$ScenePathsCopyWith<$Res> implements $ScenePathsCopyWith<$Res> {
  factory _$ScenePathsCopyWith(_ScenePaths value, $Res Function(_ScenePaths) _then) = __$ScenePathsCopyWithImpl;
@override @useResult
$Res call({
 String? screenshot, String? preview, String? webp, String? vtt, String? sprite, String? stream, String? funscript, String? interactiveHeatmap, String? caption
});




}
/// @nodoc
class __$ScenePathsCopyWithImpl<$Res>
    implements _$ScenePathsCopyWith<$Res> {
  __$ScenePathsCopyWithImpl(this._self, this._then);

  final _ScenePaths _self;
  final $Res Function(_ScenePaths) _then;

/// Create a copy of ScenePaths
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? screenshot = freezed,Object? preview = freezed,Object? webp = freezed,Object? vtt = freezed,Object? sprite = freezed,Object? stream = freezed,Object? funscript = freezed,Object? interactiveHeatmap = freezed,Object? caption = freezed,}) {
  return _then(_ScenePaths(
screenshot: freezed == screenshot ? _self.screenshot : screenshot // ignore: cast_nullable_to_non_nullable
as String?,preview: freezed == preview ? _self.preview : preview // ignore: cast_nullable_to_non_nullable
as String?,webp: freezed == webp ? _self.webp : webp // ignore: cast_nullable_to_non_nullable
as String?,vtt: freezed == vtt ? _self.vtt : vtt // ignore: cast_nullable_to_non_nullable
as String?,sprite: freezed == sprite ? _self.sprite : sprite // ignore: cast_nullable_to_non_nullable
as String?,stream: freezed == stream ? _self.stream : stream // ignore: cast_nullable_to_non_nullable
as String?,funscript: freezed == funscript ? _self.funscript : funscript // ignore: cast_nullable_to_non_nullable
as String?,interactiveHeatmap: freezed == interactiveHeatmap ? _self.interactiveHeatmap : interactiveHeatmap // ignore: cast_nullable_to_non_nullable
as String?,caption: freezed == caption ? _self.caption : caption // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$SceneGroupLink {

 EntityRef get group; int? get sceneIndex;
/// Create a copy of SceneGroupLink
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SceneGroupLinkCopyWith<SceneGroupLink> get copyWith => _$SceneGroupLinkCopyWithImpl<SceneGroupLink>(this as SceneGroupLink, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SceneGroupLink;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SceneGroupLink&&(identical(other.group, _this.group) || other.group == _this.group)&&(identical(other.sceneIndex, _this.sceneIndex) || other.sceneIndex == _this.sceneIndex));
}


@override
int get hashCode {
  final _this = this as SceneGroupLink;
  return Object.hash(runtimeType,_this.group,_this.sceneIndex);
}

@override
String toString() {
  final _this = this as SceneGroupLink;
  return 'SceneGroupLink(group: ${_this.group}, sceneIndex: ${_this.sceneIndex})';
}


}

/// @nodoc
abstract mixin class $SceneGroupLinkCopyWith<$Res>  {
  factory $SceneGroupLinkCopyWith(SceneGroupLink value, $Res Function(SceneGroupLink) _then) = _$SceneGroupLinkCopyWithImpl;
@useResult
$Res call({
 EntityRef group, int? sceneIndex
});


$EntityRefCopyWith<$Res> get group;

}
/// @nodoc
class _$SceneGroupLinkCopyWithImpl<$Res>
    implements $SceneGroupLinkCopyWith<$Res> {
  _$SceneGroupLinkCopyWithImpl(this._self, this._then);

  final SceneGroupLink _self;
  final $Res Function(SceneGroupLink) _then;

/// Create a copy of SceneGroupLink
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? group = null,Object? sceneIndex = freezed,}) {
  return _then(SceneGroupLink(
group: null == group ? _self.group : group // ignore: cast_nullable_to_non_nullable
as EntityRef,sceneIndex: freezed == sceneIndex ? _self.sceneIndex : sceneIndex // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}
/// Create a copy of SceneGroupLink
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EntityRefCopyWith<$Res> get group {
  
  return $EntityRefCopyWith<$Res>(_self.group, (value) {
    return _then(_self.copyWith(group: value));
  });
}
}


/// Adds pattern-matching-related methods to [SceneGroupLink].
extension SceneGroupLinkPatterns on SceneGroupLink {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SceneGroupLink value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SceneGroupLink() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SceneGroupLink value)  $default,){
final _that = this;
switch (_that) {
case _SceneGroupLink():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SceneGroupLink value)?  $default,){
final _that = this;
switch (_that) {
case _SceneGroupLink() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( EntityRef group,  int? sceneIndex)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SceneGroupLink() when $default != null:
return $default(_that.group,_that.sceneIndex);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( EntityRef group,  int? sceneIndex)  $default,) {final _that = this;
switch (_that) {
case _SceneGroupLink():
return $default(_that.group,_that.sceneIndex);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( EntityRef group,  int? sceneIndex)?  $default,) {final _that = this;
switch (_that) {
case _SceneGroupLink() when $default != null:
return $default(_that.group,_that.sceneIndex);case _:
  return null;

}
}

}

/// @nodoc


class _SceneGroupLink implements SceneGroupLink {
  const _SceneGroupLink({required this.group, this.sceneIndex});
  

@override final  EntityRef group;
@override final  int? sceneIndex;

/// Create a copy of SceneGroupLink
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SceneGroupLinkCopyWith<_SceneGroupLink> get copyWith => __$SceneGroupLinkCopyWithImpl<_SceneGroupLink>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SceneGroupLink&&(identical(other.group, group) || other.group == group)&&(identical(other.sceneIndex, sceneIndex) || other.sceneIndex == sceneIndex));
}


@override
int get hashCode {
    return Object.hash(runtimeType,group,sceneIndex);
}

@override
String toString() {
    return 'SceneGroupLink(group: $group, sceneIndex: $sceneIndex)';
}


}

/// @nodoc
abstract mixin class _$SceneGroupLinkCopyWith<$Res> implements $SceneGroupLinkCopyWith<$Res> {
  factory _$SceneGroupLinkCopyWith(_SceneGroupLink value, $Res Function(_SceneGroupLink) _then) = __$SceneGroupLinkCopyWithImpl;
@override @useResult
$Res call({
 EntityRef group, int? sceneIndex
});


@override $EntityRefCopyWith<$Res> get group;

}
/// @nodoc
class __$SceneGroupLinkCopyWithImpl<$Res>
    implements _$SceneGroupLinkCopyWith<$Res> {
  __$SceneGroupLinkCopyWithImpl(this._self, this._then);

  final _SceneGroupLink _self;
  final $Res Function(_SceneGroupLink) _then;

/// Create a copy of SceneGroupLink
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? group = null,Object? sceneIndex = freezed,}) {
  return _then(_SceneGroupLink(
group: null == group ? _self.group : group // ignore: cast_nullable_to_non_nullable
as EntityRef,sceneIndex: freezed == sceneIndex ? _self.sceneIndex : sceneIndex // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

/// Create a copy of SceneGroupLink
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EntityRefCopyWith<$Res> get group {
  
  return $EntityRefCopyWith<$Res>(_self.group, (value) {
    return _then(_self.copyWith(group: value));
  });
}
}

/// @nodoc
mixin _$SceneStream {

 String get url; String? get mimeType; String? get label;
/// Create a copy of SceneStream
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SceneStreamCopyWith<SceneStream> get copyWith => _$SceneStreamCopyWithImpl<SceneStream>(this as SceneStream, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SceneStream;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SceneStream&&(identical(other.url, _this.url) || other.url == _this.url)&&(identical(other.mimeType, _this.mimeType) || other.mimeType == _this.mimeType)&&(identical(other.label, _this.label) || other.label == _this.label));
}


@override
int get hashCode {
  final _this = this as SceneStream;
  return Object.hash(runtimeType,_this.url,_this.mimeType,_this.label);
}

@override
String toString() {
  final _this = this as SceneStream;
  return 'SceneStream(url: ${_this.url}, mimeType: ${_this.mimeType}, label: ${_this.label})';
}


}

/// @nodoc
abstract mixin class $SceneStreamCopyWith<$Res>  {
  factory $SceneStreamCopyWith(SceneStream value, $Res Function(SceneStream) _then) = _$SceneStreamCopyWithImpl;
@useResult
$Res call({
 String url, String? mimeType, String? label
});




}
/// @nodoc
class _$SceneStreamCopyWithImpl<$Res>
    implements $SceneStreamCopyWith<$Res> {
  _$SceneStreamCopyWithImpl(this._self, this._then);

  final SceneStream _self;
  final $Res Function(SceneStream) _then;

/// Create a copy of SceneStream
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? url = null,Object? mimeType = freezed,Object? label = freezed,}) {
  return _then(SceneStream(
url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,mimeType: freezed == mimeType ? _self.mimeType : mimeType // ignore: cast_nullable_to_non_nullable
as String?,label: freezed == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [SceneStream].
extension SceneStreamPatterns on SceneStream {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SceneStream value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SceneStream() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SceneStream value)  $default,){
final _that = this;
switch (_that) {
case _SceneStream():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SceneStream value)?  $default,){
final _that = this;
switch (_that) {
case _SceneStream() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String url,  String? mimeType,  String? label)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SceneStream() when $default != null:
return $default(_that.url,_that.mimeType,_that.label);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String url,  String? mimeType,  String? label)  $default,) {final _that = this;
switch (_that) {
case _SceneStream():
return $default(_that.url,_that.mimeType,_that.label);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String url,  String? mimeType,  String? label)?  $default,) {final _that = this;
switch (_that) {
case _SceneStream() when $default != null:
return $default(_that.url,_that.mimeType,_that.label);case _:
  return null;

}
}

}

/// @nodoc


class _SceneStream implements SceneStream {
  const _SceneStream({required this.url, this.mimeType, this.label});
  

@override final  String url;
@override final  String? mimeType;
@override final  String? label;

/// Create a copy of SceneStream
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SceneStreamCopyWith<_SceneStream> get copyWith => __$SceneStreamCopyWithImpl<_SceneStream>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SceneStream&&(identical(other.url, url) || other.url == url)&&(identical(other.mimeType, mimeType) || other.mimeType == mimeType)&&(identical(other.label, label) || other.label == label));
}


@override
int get hashCode {
    return Object.hash(runtimeType,url,mimeType,label);
}

@override
String toString() {
    return 'SceneStream(url: $url, mimeType: $mimeType, label: $label)';
}


}

/// @nodoc
abstract mixin class _$SceneStreamCopyWith<$Res> implements $SceneStreamCopyWith<$Res> {
  factory _$SceneStreamCopyWith(_SceneStream value, $Res Function(_SceneStream) _then) = __$SceneStreamCopyWithImpl;
@override @useResult
$Res call({
 String url, String? mimeType, String? label
});




}
/// @nodoc
class __$SceneStreamCopyWithImpl<$Res>
    implements _$SceneStreamCopyWith<$Res> {
  __$SceneStreamCopyWithImpl(this._self, this._then);

  final _SceneStream _self;
  final $Res Function(_SceneStream) _then;

/// Create a copy of SceneStream
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? url = null,Object? mimeType = freezed,Object? label = freezed,}) {
  return _then(_SceneStream(
url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,mimeType: freezed == mimeType ? _self.mimeType : mimeType // ignore: cast_nullable_to_non_nullable
as String?,label: freezed == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$SceneCaption {

 String get languageCode;/// File type, e.g. `vtt` or `srt`.
 String get captionType;
/// Create a copy of SceneCaption
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SceneCaptionCopyWith<SceneCaption> get copyWith => _$SceneCaptionCopyWithImpl<SceneCaption>(this as SceneCaption, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SceneCaption;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SceneCaption&&(identical(other.languageCode, _this.languageCode) || other.languageCode == _this.languageCode)&&(identical(other.captionType, _this.captionType) || other.captionType == _this.captionType));
}


@override
int get hashCode {
  final _this = this as SceneCaption;
  return Object.hash(runtimeType,_this.languageCode,_this.captionType);
}

@override
String toString() {
  final _this = this as SceneCaption;
  return 'SceneCaption(languageCode: ${_this.languageCode}, captionType: ${_this.captionType})';
}


}

/// @nodoc
abstract mixin class $SceneCaptionCopyWith<$Res>  {
  factory $SceneCaptionCopyWith(SceneCaption value, $Res Function(SceneCaption) _then) = _$SceneCaptionCopyWithImpl;
@useResult
$Res call({
 String languageCode, String captionType
});




}
/// @nodoc
class _$SceneCaptionCopyWithImpl<$Res>
    implements $SceneCaptionCopyWith<$Res> {
  _$SceneCaptionCopyWithImpl(this._self, this._then);

  final SceneCaption _self;
  final $Res Function(SceneCaption) _then;

/// Create a copy of SceneCaption
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? languageCode = null,Object? captionType = null,}) {
  return _then(SceneCaption(
languageCode: null == languageCode ? _self.languageCode : languageCode // ignore: cast_nullable_to_non_nullable
as String,captionType: null == captionType ? _self.captionType : captionType // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [SceneCaption].
extension SceneCaptionPatterns on SceneCaption {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SceneCaption value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SceneCaption() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SceneCaption value)  $default,){
final _that = this;
switch (_that) {
case _SceneCaption():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SceneCaption value)?  $default,){
final _that = this;
switch (_that) {
case _SceneCaption() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String languageCode,  String captionType)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SceneCaption() when $default != null:
return $default(_that.languageCode,_that.captionType);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String languageCode,  String captionType)  $default,) {final _that = this;
switch (_that) {
case _SceneCaption():
return $default(_that.languageCode,_that.captionType);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String languageCode,  String captionType)?  $default,) {final _that = this;
switch (_that) {
case _SceneCaption() when $default != null:
return $default(_that.languageCode,_that.captionType);case _:
  return null;

}
}

}

/// @nodoc


class _SceneCaption implements SceneCaption {
  const _SceneCaption({required this.languageCode, required this.captionType});
  

@override final  String languageCode;
/// File type, e.g. `vtt` or `srt`.
@override final  String captionType;

/// Create a copy of SceneCaption
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SceneCaptionCopyWith<_SceneCaption> get copyWith => __$SceneCaptionCopyWithImpl<_SceneCaption>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SceneCaption&&(identical(other.languageCode, languageCode) || other.languageCode == languageCode)&&(identical(other.captionType, captionType) || other.captionType == captionType));
}


@override
int get hashCode {
    return Object.hash(runtimeType,languageCode,captionType);
}

@override
String toString() {
    return 'SceneCaption(languageCode: $languageCode, captionType: $captionType)';
}


}

/// @nodoc
abstract mixin class _$SceneCaptionCopyWith<$Res> implements $SceneCaptionCopyWith<$Res> {
  factory _$SceneCaptionCopyWith(_SceneCaption value, $Res Function(_SceneCaption) _then) = __$SceneCaptionCopyWithImpl;
@override @useResult
$Res call({
 String languageCode, String captionType
});




}
/// @nodoc
class __$SceneCaptionCopyWithImpl<$Res>
    implements _$SceneCaptionCopyWith<$Res> {
  __$SceneCaptionCopyWithImpl(this._self, this._then);

  final _SceneCaption _self;
  final $Res Function(_SceneCaption) _then;

/// Create a copy of SceneCaption
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? languageCode = null,Object? captionType = null,}) {
  return _then(_SceneCaption(
languageCode: null == languageCode ? _self.languageCode : languageCode // ignore: cast_nullable_to_non_nullable
as String,captionType: null == captionType ? _self.captionType : captionType // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$SceneCard {

 String get id; String? get title; String? get code; PartialDate? get date; int? get rating100; bool get organized; int get oCounter; bool get interactive; double? get resumeTimeSeconds; double? get playDurationSeconds; int get playCount; DateTime? get lastPlayedAt; DateTime get createdAt; DateTime get updatedAt; ScenePaths get paths; List<MediaFileInfo> get files; EntityRef? get studio; List<PerformerRef> get performers; List<EntityRef> get tags; int get markerCount; int get galleryCount; List<SceneGroupLink> get groups;
/// Create a copy of SceneCard
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SceneCardCopyWith<SceneCard> get copyWith => _$SceneCardCopyWithImpl<SceneCard>(this as SceneCard, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SceneCard;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SceneCard&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.rating100, _this.rating100) || other.rating100 == _this.rating100)&&(identical(other.organized, _this.organized) || other.organized == _this.organized)&&(identical(other.oCounter, _this.oCounter) || other.oCounter == _this.oCounter)&&(identical(other.interactive, _this.interactive) || other.interactive == _this.interactive)&&(identical(other.resumeTimeSeconds, _this.resumeTimeSeconds) || other.resumeTimeSeconds == _this.resumeTimeSeconds)&&(identical(other.playDurationSeconds, _this.playDurationSeconds) || other.playDurationSeconds == _this.playDurationSeconds)&&(identical(other.playCount, _this.playCount) || other.playCount == _this.playCount)&&(identical(other.lastPlayedAt, _this.lastPlayedAt) || other.lastPlayedAt == _this.lastPlayedAt)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.paths, _this.paths) || other.paths == _this.paths)&&const DeepCollectionEquality().equals(other.files, _this.files)&&(identical(other.studio, _this.studio) || other.studio == _this.studio)&&const DeepCollectionEquality().equals(other.performers, _this.performers)&&const DeepCollectionEquality().equals(other.tags, _this.tags)&&(identical(other.markerCount, _this.markerCount) || other.markerCount == _this.markerCount)&&(identical(other.galleryCount, _this.galleryCount) || other.galleryCount == _this.galleryCount)&&const DeepCollectionEquality().equals(other.groups, _this.groups));
}


@override
int get hashCode {
  final _this = this as SceneCard;
  return Object.hashAll([runtimeType,_this.id,_this.title,_this.code,_this.date,_this.rating100,_this.organized,_this.oCounter,_this.interactive,_this.resumeTimeSeconds,_this.playDurationSeconds,_this.playCount,_this.lastPlayedAt,_this.createdAt,_this.updatedAt,_this.paths,const DeepCollectionEquality().hash(_this.files),_this.studio,const DeepCollectionEquality().hash(_this.performers),const DeepCollectionEquality().hash(_this.tags),_this.markerCount,_this.galleryCount,const DeepCollectionEquality().hash(_this.groups)]);
}

@override
String toString() {
  final _this = this as SceneCard;
  return 'SceneCard(id: ${_this.id}, title: ${_this.title}, code: ${_this.code}, date: ${_this.date}, rating100: ${_this.rating100}, organized: ${_this.organized}, oCounter: ${_this.oCounter}, interactive: ${_this.interactive}, resumeTimeSeconds: ${_this.resumeTimeSeconds}, playDurationSeconds: ${_this.playDurationSeconds}, playCount: ${_this.playCount}, lastPlayedAt: ${_this.lastPlayedAt}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, paths: ${_this.paths}, files: ${_this.files}, studio: ${_this.studio}, performers: ${_this.performers}, tags: ${_this.tags}, markerCount: ${_this.markerCount}, galleryCount: ${_this.galleryCount}, groups: ${_this.groups})';
}


}

/// @nodoc
abstract mixin class $SceneCardCopyWith<$Res>  {
  factory $SceneCardCopyWith(SceneCard value, $Res Function(SceneCard) _then) = _$SceneCardCopyWithImpl;
@useResult
$Res call({
 String id, String? title, String? code, PartialDate? date, int? rating100, bool organized, int oCounter, bool interactive, double? resumeTimeSeconds, double? playDurationSeconds, int playCount, DateTime? lastPlayedAt, DateTime createdAt, DateTime updatedAt, ScenePaths paths, List<MediaFileInfo> files, EntityRef? studio, List<PerformerRef> performers, List<EntityRef> tags, int markerCount, int galleryCount, List<SceneGroupLink> groups
});


$PartialDateCopyWith<$Res>? get date;$ScenePathsCopyWith<$Res> get paths;$EntityRefCopyWith<$Res>? get studio;

}
/// @nodoc
class _$SceneCardCopyWithImpl<$Res>
    implements $SceneCardCopyWith<$Res> {
  _$SceneCardCopyWithImpl(this._self, this._then);

  final SceneCard _self;
  final $Res Function(SceneCard) _then;

/// Create a copy of SceneCard
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = freezed,Object? code = freezed,Object? date = freezed,Object? rating100 = freezed,Object? organized = null,Object? oCounter = null,Object? interactive = null,Object? resumeTimeSeconds = freezed,Object? playDurationSeconds = freezed,Object? playCount = null,Object? lastPlayedAt = freezed,Object? createdAt = null,Object? updatedAt = null,Object? paths = null,Object? files = null,Object? studio = freezed,Object? performers = null,Object? tags = null,Object? markerCount = null,Object? galleryCount = null,Object? groups = null,}) {
  return _then(SceneCard(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,code: freezed == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String?,date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as PartialDate?,rating100: freezed == rating100 ? _self.rating100 : rating100 // ignore: cast_nullable_to_non_nullable
as int?,organized: null == organized ? _self.organized : organized // ignore: cast_nullable_to_non_nullable
as bool,oCounter: null == oCounter ? _self.oCounter : oCounter // ignore: cast_nullable_to_non_nullable
as int,interactive: null == interactive ? _self.interactive : interactive // ignore: cast_nullable_to_non_nullable
as bool,resumeTimeSeconds: freezed == resumeTimeSeconds ? _self.resumeTimeSeconds : resumeTimeSeconds // ignore: cast_nullable_to_non_nullable
as double?,playDurationSeconds: freezed == playDurationSeconds ? _self.playDurationSeconds : playDurationSeconds // ignore: cast_nullable_to_non_nullable
as double?,playCount: null == playCount ? _self.playCount : playCount // ignore: cast_nullable_to_non_nullable
as int,lastPlayedAt: freezed == lastPlayedAt ? _self.lastPlayedAt : lastPlayedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,paths: null == paths ? _self.paths : paths // ignore: cast_nullable_to_non_nullable
as ScenePaths,files: null == files ? _self.files : files // ignore: cast_nullable_to_non_nullable
as List<MediaFileInfo>,studio: freezed == studio ? _self.studio : studio // ignore: cast_nullable_to_non_nullable
as EntityRef?,performers: null == performers ? _self.performers : performers // ignore: cast_nullable_to_non_nullable
as List<PerformerRef>,tags: null == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as List<EntityRef>,markerCount: null == markerCount ? _self.markerCount : markerCount // ignore: cast_nullable_to_non_nullable
as int,galleryCount: null == galleryCount ? _self.galleryCount : galleryCount // ignore: cast_nullable_to_non_nullable
as int,groups: null == groups ? _self.groups : groups // ignore: cast_nullable_to_non_nullable
as List<SceneGroupLink>,
  ));
}
/// Create a copy of SceneCard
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
}/// Create a copy of SceneCard
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ScenePathsCopyWith<$Res> get paths {
  
  return $ScenePathsCopyWith<$Res>(_self.paths, (value) {
    return _then(_self.copyWith(paths: value));
  });
}/// Create a copy of SceneCard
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


/// Adds pattern-matching-related methods to [SceneCard].
extension SceneCardPatterns on SceneCard {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SceneCard value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SceneCard() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SceneCard value)  $default,){
final _that = this;
switch (_that) {
case _SceneCard():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SceneCard value)?  $default,){
final _that = this;
switch (_that) {
case _SceneCard() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String? title,  String? code,  PartialDate? date,  int? rating100,  bool organized,  int oCounter,  bool interactive,  double? resumeTimeSeconds,  double? playDurationSeconds,  int playCount,  DateTime? lastPlayedAt,  DateTime createdAt,  DateTime updatedAt,  ScenePaths paths,  List<MediaFileInfo> files,  EntityRef? studio,  List<PerformerRef> performers,  List<EntityRef> tags,  int markerCount,  int galleryCount,  List<SceneGroupLink> groups)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SceneCard() when $default != null:
return $default(_that.id,_that.title,_that.code,_that.date,_that.rating100,_that.organized,_that.oCounter,_that.interactive,_that.resumeTimeSeconds,_that.playDurationSeconds,_that.playCount,_that.lastPlayedAt,_that.createdAt,_that.updatedAt,_that.paths,_that.files,_that.studio,_that.performers,_that.tags,_that.markerCount,_that.galleryCount,_that.groups);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String? title,  String? code,  PartialDate? date,  int? rating100,  bool organized,  int oCounter,  bool interactive,  double? resumeTimeSeconds,  double? playDurationSeconds,  int playCount,  DateTime? lastPlayedAt,  DateTime createdAt,  DateTime updatedAt,  ScenePaths paths,  List<MediaFileInfo> files,  EntityRef? studio,  List<PerformerRef> performers,  List<EntityRef> tags,  int markerCount,  int galleryCount,  List<SceneGroupLink> groups)  $default,) {final _that = this;
switch (_that) {
case _SceneCard():
return $default(_that.id,_that.title,_that.code,_that.date,_that.rating100,_that.organized,_that.oCounter,_that.interactive,_that.resumeTimeSeconds,_that.playDurationSeconds,_that.playCount,_that.lastPlayedAt,_that.createdAt,_that.updatedAt,_that.paths,_that.files,_that.studio,_that.performers,_that.tags,_that.markerCount,_that.galleryCount,_that.groups);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String? title,  String? code,  PartialDate? date,  int? rating100,  bool organized,  int oCounter,  bool interactive,  double? resumeTimeSeconds,  double? playDurationSeconds,  int playCount,  DateTime? lastPlayedAt,  DateTime createdAt,  DateTime updatedAt,  ScenePaths paths,  List<MediaFileInfo> files,  EntityRef? studio,  List<PerformerRef> performers,  List<EntityRef> tags,  int markerCount,  int galleryCount,  List<SceneGroupLink> groups)?  $default,) {final _that = this;
switch (_that) {
case _SceneCard() when $default != null:
return $default(_that.id,_that.title,_that.code,_that.date,_that.rating100,_that.organized,_that.oCounter,_that.interactive,_that.resumeTimeSeconds,_that.playDurationSeconds,_that.playCount,_that.lastPlayedAt,_that.createdAt,_that.updatedAt,_that.paths,_that.files,_that.studio,_that.performers,_that.tags,_that.markerCount,_that.galleryCount,_that.groups);case _:
  return null;

}
}

}

/// @nodoc


class _SceneCard extends SceneCard {
  const _SceneCard({required this.id, this.title, this.code, this.date, this.rating100, this.organized = false, this.oCounter = 0, this.interactive = false, this.resumeTimeSeconds, this.playDurationSeconds, this.playCount = 0, this.lastPlayedAt, required this.createdAt, required this.updatedAt, this.paths = const ScenePaths(),  List<MediaFileInfo> files = const <MediaFileInfo>[], this.studio,  List<PerformerRef> performers = const <PerformerRef>[],  List<EntityRef> tags = const <EntityRef>[], this.markerCount = 0, this.galleryCount = 0,  List<SceneGroupLink> groups = const <SceneGroupLink>[]}): _files = files,_performers = performers,_tags = tags,_groups = groups,super._();
  

@override final  String id;
@override final  String? title;
@override final  String? code;
@override final  PartialDate? date;
@override final  int? rating100;
@override@JsonKey() final  bool organized;
@override@JsonKey() final  int oCounter;
@override@JsonKey() final  bool interactive;
@override final  double? resumeTimeSeconds;
@override final  double? playDurationSeconds;
@override@JsonKey() final  int playCount;
@override final  DateTime? lastPlayedAt;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override@JsonKey() final  ScenePaths paths;
 final  List<MediaFileInfo> _files;
@override@JsonKey() List<MediaFileInfo> get files {
  if (_files is EqualUnmodifiableListView) return _files;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_files);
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

@override@JsonKey() final  int markerCount;
@override@JsonKey() final  int galleryCount;
 final  List<SceneGroupLink> _groups;
@override@JsonKey() List<SceneGroupLink> get groups {
  if (_groups is EqualUnmodifiableListView) return _groups;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_groups);
}


/// Create a copy of SceneCard
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SceneCardCopyWith<_SceneCard> get copyWith => __$SceneCardCopyWithImpl<_SceneCard>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SceneCard&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.code, code) || other.code == code)&&(identical(other.date, date) || other.date == date)&&(identical(other.rating100, rating100) || other.rating100 == rating100)&&(identical(other.organized, organized) || other.organized == organized)&&(identical(other.oCounter, oCounter) || other.oCounter == oCounter)&&(identical(other.interactive, interactive) || other.interactive == interactive)&&(identical(other.resumeTimeSeconds, resumeTimeSeconds) || other.resumeTimeSeconds == resumeTimeSeconds)&&(identical(other.playDurationSeconds, playDurationSeconds) || other.playDurationSeconds == playDurationSeconds)&&(identical(other.playCount, playCount) || other.playCount == playCount)&&(identical(other.lastPlayedAt, lastPlayedAt) || other.lastPlayedAt == lastPlayedAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.paths, paths) || other.paths == paths)&&const DeepCollectionEquality().equals(other.files, _files)&&(identical(other.studio, studio) || other.studio == studio)&&const DeepCollectionEquality().equals(other.performers, _performers)&&const DeepCollectionEquality().equals(other.tags, _tags)&&(identical(other.markerCount, markerCount) || other.markerCount == markerCount)&&(identical(other.galleryCount, galleryCount) || other.galleryCount == galleryCount)&&const DeepCollectionEquality().equals(other.groups, _groups));
}


@override
int get hashCode {
    return Object.hashAll([runtimeType,id,title,code,date,rating100,organized,oCounter,interactive,resumeTimeSeconds,playDurationSeconds,playCount,lastPlayedAt,createdAt,updatedAt,paths,const DeepCollectionEquality().hash(_files),studio,const DeepCollectionEquality().hash(_performers),const DeepCollectionEquality().hash(_tags),markerCount,galleryCount,const DeepCollectionEquality().hash(_groups)]);
}

@override
String toString() {
    return 'SceneCard(id: $id, title: $title, code: $code, date: $date, rating100: $rating100, organized: $organized, oCounter: $oCounter, interactive: $interactive, resumeTimeSeconds: $resumeTimeSeconds, playDurationSeconds: $playDurationSeconds, playCount: $playCount, lastPlayedAt: $lastPlayedAt, createdAt: $createdAt, updatedAt: $updatedAt, paths: $paths, files: $files, studio: $studio, performers: $performers, tags: $tags, markerCount: $markerCount, galleryCount: $galleryCount, groups: $groups)';
}


}

/// @nodoc
abstract mixin class _$SceneCardCopyWith<$Res> implements $SceneCardCopyWith<$Res> {
  factory _$SceneCardCopyWith(_SceneCard value, $Res Function(_SceneCard) _then) = __$SceneCardCopyWithImpl;
@override @useResult
$Res call({
 String id, String? title, String? code, PartialDate? date, int? rating100, bool organized, int oCounter, bool interactive, double? resumeTimeSeconds, double? playDurationSeconds, int playCount, DateTime? lastPlayedAt, DateTime createdAt, DateTime updatedAt, ScenePaths paths, List<MediaFileInfo> files, EntityRef? studio, List<PerformerRef> performers, List<EntityRef> tags, int markerCount, int galleryCount, List<SceneGroupLink> groups
});


@override $PartialDateCopyWith<$Res>? get date;@override $ScenePathsCopyWith<$Res> get paths;@override $EntityRefCopyWith<$Res>? get studio;

}
/// @nodoc
class __$SceneCardCopyWithImpl<$Res>
    implements _$SceneCardCopyWith<$Res> {
  __$SceneCardCopyWithImpl(this._self, this._then);

  final _SceneCard _self;
  final $Res Function(_SceneCard) _then;

/// Create a copy of SceneCard
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = freezed,Object? code = freezed,Object? date = freezed,Object? rating100 = freezed,Object? organized = null,Object? oCounter = null,Object? interactive = null,Object? resumeTimeSeconds = freezed,Object? playDurationSeconds = freezed,Object? playCount = null,Object? lastPlayedAt = freezed,Object? createdAt = null,Object? updatedAt = null,Object? paths = null,Object? files = null,Object? studio = freezed,Object? performers = null,Object? tags = null,Object? markerCount = null,Object? galleryCount = null,Object? groups = null,}) {
  return _then(_SceneCard(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,code: freezed == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String?,date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as PartialDate?,rating100: freezed == rating100 ? _self.rating100 : rating100 // ignore: cast_nullable_to_non_nullable
as int?,organized: null == organized ? _self.organized : organized // ignore: cast_nullable_to_non_nullable
as bool,oCounter: null == oCounter ? _self.oCounter : oCounter // ignore: cast_nullable_to_non_nullable
as int,interactive: null == interactive ? _self.interactive : interactive // ignore: cast_nullable_to_non_nullable
as bool,resumeTimeSeconds: freezed == resumeTimeSeconds ? _self.resumeTimeSeconds : resumeTimeSeconds // ignore: cast_nullable_to_non_nullable
as double?,playDurationSeconds: freezed == playDurationSeconds ? _self.playDurationSeconds : playDurationSeconds // ignore: cast_nullable_to_non_nullable
as double?,playCount: null == playCount ? _self.playCount : playCount // ignore: cast_nullable_to_non_nullable
as int,lastPlayedAt: freezed == lastPlayedAt ? _self.lastPlayedAt : lastPlayedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,paths: null == paths ? _self.paths : paths // ignore: cast_nullable_to_non_nullable
as ScenePaths,files: null == files ? _self._files : files // ignore: cast_nullable_to_non_nullable
as List<MediaFileInfo>,studio: freezed == studio ? _self.studio : studio // ignore: cast_nullable_to_non_nullable
as EntityRef?,performers: null == performers ? _self._performers : performers // ignore: cast_nullable_to_non_nullable
as List<PerformerRef>,tags: null == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
as List<EntityRef>,markerCount: null == markerCount ? _self.markerCount : markerCount // ignore: cast_nullable_to_non_nullable
as int,galleryCount: null == galleryCount ? _self.galleryCount : galleryCount // ignore: cast_nullable_to_non_nullable
as int,groups: null == groups ? _self._groups : groups // ignore: cast_nullable_to_non_nullable
as List<SceneGroupLink>,
  ));
}

/// Create a copy of SceneCard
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
}/// Create a copy of SceneCard
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ScenePathsCopyWith<$Res> get paths {
  
  return $ScenePathsCopyWith<$Res>(_self.paths, (value) {
    return _then(_self.copyWith(paths: value));
  });
}/// Create a copy of SceneCard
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
mixin _$SceneDetail {

/// Card fields; on a detail response its [SceneCard.paths] has every
/// path, its files carry full video file fields, and tags/groups carry
/// images.
 SceneCard get card; String? get details; String? get director; List<String> get urls; int? get interactiveSpeed; List<DateTime> get playHistory; List<DateTime> get oHistory; List<SceneCaption> get captions; List<SceneStream> get streams; List<SceneMarkerCard> get markers; List<EntityRef> get galleries; List<StashIdLink> get stashIds; Map<String, dynamic> get customFields;
/// Create a copy of SceneDetail
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SceneDetailCopyWith<SceneDetail> get copyWith => _$SceneDetailCopyWithImpl<SceneDetail>(this as SceneDetail, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SceneDetail;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SceneDetail&&(identical(other.card, _this.card) || other.card == _this.card)&&(identical(other.details, _this.details) || other.details == _this.details)&&(identical(other.director, _this.director) || other.director == _this.director)&&const DeepCollectionEquality().equals(other.urls, _this.urls)&&(identical(other.interactiveSpeed, _this.interactiveSpeed) || other.interactiveSpeed == _this.interactiveSpeed)&&const DeepCollectionEquality().equals(other.playHistory, _this.playHistory)&&const DeepCollectionEquality().equals(other.oHistory, _this.oHistory)&&const DeepCollectionEquality().equals(other.captions, _this.captions)&&const DeepCollectionEquality().equals(other.streams, _this.streams)&&const DeepCollectionEquality().equals(other.markers, _this.markers)&&const DeepCollectionEquality().equals(other.galleries, _this.galleries)&&const DeepCollectionEquality().equals(other.stashIds, _this.stashIds)&&const DeepCollectionEquality().equals(other.customFields, _this.customFields));
}


@override
int get hashCode {
  final _this = this as SceneDetail;
  return Object.hash(runtimeType,_this.card,_this.details,_this.director,const DeepCollectionEquality().hash(_this.urls),_this.interactiveSpeed,const DeepCollectionEquality().hash(_this.playHistory),const DeepCollectionEquality().hash(_this.oHistory),const DeepCollectionEquality().hash(_this.captions),const DeepCollectionEquality().hash(_this.streams),const DeepCollectionEquality().hash(_this.markers),const DeepCollectionEquality().hash(_this.galleries),const DeepCollectionEquality().hash(_this.stashIds),const DeepCollectionEquality().hash(_this.customFields));
}

@override
String toString() {
  final _this = this as SceneDetail;
  return 'SceneDetail(card: ${_this.card}, details: ${_this.details}, director: ${_this.director}, urls: ${_this.urls}, interactiveSpeed: ${_this.interactiveSpeed}, playHistory: ${_this.playHistory}, oHistory: ${_this.oHistory}, captions: ${_this.captions}, streams: ${_this.streams}, markers: ${_this.markers}, galleries: ${_this.galleries}, stashIds: ${_this.stashIds}, customFields: ${_this.customFields})';
}


}

/// @nodoc
abstract mixin class $SceneDetailCopyWith<$Res>  {
  factory $SceneDetailCopyWith(SceneDetail value, $Res Function(SceneDetail) _then) = _$SceneDetailCopyWithImpl;
@useResult
$Res call({
 SceneCard card, String? details, String? director, List<String> urls, int? interactiveSpeed, List<DateTime> playHistory, List<DateTime> oHistory, List<SceneCaption> captions, List<SceneStream> streams, List<SceneMarkerCard> markers, List<EntityRef> galleries, List<StashIdLink> stashIds, Map<String, dynamic> customFields
});


$SceneCardCopyWith<$Res> get card;

}
/// @nodoc
class _$SceneDetailCopyWithImpl<$Res>
    implements $SceneDetailCopyWith<$Res> {
  _$SceneDetailCopyWithImpl(this._self, this._then);

  final SceneDetail _self;
  final $Res Function(SceneDetail) _then;

/// Create a copy of SceneDetail
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? card = null,Object? details = freezed,Object? director = freezed,Object? urls = null,Object? interactiveSpeed = freezed,Object? playHistory = null,Object? oHistory = null,Object? captions = null,Object? streams = null,Object? markers = null,Object? galleries = null,Object? stashIds = null,Object? customFields = null,}) {
  return _then(SceneDetail(
card: null == card ? _self.card : card // ignore: cast_nullable_to_non_nullable
as SceneCard,details: freezed == details ? _self.details : details // ignore: cast_nullable_to_non_nullable
as String?,director: freezed == director ? _self.director : director // ignore: cast_nullable_to_non_nullable
as String?,urls: null == urls ? _self.urls : urls // ignore: cast_nullable_to_non_nullable
as List<String>,interactiveSpeed: freezed == interactiveSpeed ? _self.interactiveSpeed : interactiveSpeed // ignore: cast_nullable_to_non_nullable
as int?,playHistory: null == playHistory ? _self.playHistory : playHistory // ignore: cast_nullable_to_non_nullable
as List<DateTime>,oHistory: null == oHistory ? _self.oHistory : oHistory // ignore: cast_nullable_to_non_nullable
as List<DateTime>,captions: null == captions ? _self.captions : captions // ignore: cast_nullable_to_non_nullable
as List<SceneCaption>,streams: null == streams ? _self.streams : streams // ignore: cast_nullable_to_non_nullable
as List<SceneStream>,markers: null == markers ? _self.markers : markers // ignore: cast_nullable_to_non_nullable
as List<SceneMarkerCard>,galleries: null == galleries ? _self.galleries : galleries // ignore: cast_nullable_to_non_nullable
as List<EntityRef>,stashIds: null == stashIds ? _self.stashIds : stashIds // ignore: cast_nullable_to_non_nullable
as List<StashIdLink>,customFields: null == customFields ? _self.customFields : customFields // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,
  ));
}
/// Create a copy of SceneDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SceneCardCopyWith<$Res> get card {
  
  return $SceneCardCopyWith<$Res>(_self.card, (value) {
    return _then(_self.copyWith(card: value));
  });
}
}


/// Adds pattern-matching-related methods to [SceneDetail].
extension SceneDetailPatterns on SceneDetail {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SceneDetail value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SceneDetail() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SceneDetail value)  $default,){
final _that = this;
switch (_that) {
case _SceneDetail():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SceneDetail value)?  $default,){
final _that = this;
switch (_that) {
case _SceneDetail() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( SceneCard card,  String? details,  String? director,  List<String> urls,  int? interactiveSpeed,  List<DateTime> playHistory,  List<DateTime> oHistory,  List<SceneCaption> captions,  List<SceneStream> streams,  List<SceneMarkerCard> markers,  List<EntityRef> galleries,  List<StashIdLink> stashIds,  Map<String, dynamic> customFields)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SceneDetail() when $default != null:
return $default(_that.card,_that.details,_that.director,_that.urls,_that.interactiveSpeed,_that.playHistory,_that.oHistory,_that.captions,_that.streams,_that.markers,_that.galleries,_that.stashIds,_that.customFields);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( SceneCard card,  String? details,  String? director,  List<String> urls,  int? interactiveSpeed,  List<DateTime> playHistory,  List<DateTime> oHistory,  List<SceneCaption> captions,  List<SceneStream> streams,  List<SceneMarkerCard> markers,  List<EntityRef> galleries,  List<StashIdLink> stashIds,  Map<String, dynamic> customFields)  $default,) {final _that = this;
switch (_that) {
case _SceneDetail():
return $default(_that.card,_that.details,_that.director,_that.urls,_that.interactiveSpeed,_that.playHistory,_that.oHistory,_that.captions,_that.streams,_that.markers,_that.galleries,_that.stashIds,_that.customFields);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( SceneCard card,  String? details,  String? director,  List<String> urls,  int? interactiveSpeed,  List<DateTime> playHistory,  List<DateTime> oHistory,  List<SceneCaption> captions,  List<SceneStream> streams,  List<SceneMarkerCard> markers,  List<EntityRef> galleries,  List<StashIdLink> stashIds,  Map<String, dynamic> customFields)?  $default,) {final _that = this;
switch (_that) {
case _SceneDetail() when $default != null:
return $default(_that.card,_that.details,_that.director,_that.urls,_that.interactiveSpeed,_that.playHistory,_that.oHistory,_that.captions,_that.streams,_that.markers,_that.galleries,_that.stashIds,_that.customFields);case _:
  return null;

}
}

}

/// @nodoc


class _SceneDetail implements SceneDetail {
  const _SceneDetail({required this.card, this.details, this.director,  List<String> urls = const <String>[], this.interactiveSpeed,  List<DateTime> playHistory = const <DateTime>[],  List<DateTime> oHistory = const <DateTime>[],  List<SceneCaption> captions = const <SceneCaption>[],  List<SceneStream> streams = const <SceneStream>[],  List<SceneMarkerCard> markers = const <SceneMarkerCard>[],  List<EntityRef> galleries = const <EntityRef>[],  List<StashIdLink> stashIds = const <StashIdLink>[],  Map<String, dynamic> customFields = const <String, dynamic>{}}): _urls = urls,_playHistory = playHistory,_oHistory = oHistory,_captions = captions,_streams = streams,_markers = markers,_galleries = galleries,_stashIds = stashIds,_customFields = customFields;
  

/// Card fields; on a detail response its [SceneCard.paths] has every
/// path, its files carry full video file fields, and tags/groups carry
/// images.
@override final  SceneCard card;
@override final  String? details;
@override final  String? director;
 final  List<String> _urls;
@override@JsonKey() List<String> get urls {
  if (_urls is EqualUnmodifiableListView) return _urls;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_urls);
}

@override final  int? interactiveSpeed;
 final  List<DateTime> _playHistory;
@override@JsonKey() List<DateTime> get playHistory {
  if (_playHistory is EqualUnmodifiableListView) return _playHistory;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_playHistory);
}

 final  List<DateTime> _oHistory;
@override@JsonKey() List<DateTime> get oHistory {
  if (_oHistory is EqualUnmodifiableListView) return _oHistory;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_oHistory);
}

 final  List<SceneCaption> _captions;
@override@JsonKey() List<SceneCaption> get captions {
  if (_captions is EqualUnmodifiableListView) return _captions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_captions);
}

 final  List<SceneStream> _streams;
@override@JsonKey() List<SceneStream> get streams {
  if (_streams is EqualUnmodifiableListView) return _streams;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_streams);
}

 final  List<SceneMarkerCard> _markers;
@override@JsonKey() List<SceneMarkerCard> get markers {
  if (_markers is EqualUnmodifiableListView) return _markers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_markers);
}

 final  List<EntityRef> _galleries;
@override@JsonKey() List<EntityRef> get galleries {
  if (_galleries is EqualUnmodifiableListView) return _galleries;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_galleries);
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


/// Create a copy of SceneDetail
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SceneDetailCopyWith<_SceneDetail> get copyWith => __$SceneDetailCopyWithImpl<_SceneDetail>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SceneDetail&&(identical(other.card, card) || other.card == card)&&(identical(other.details, details) || other.details == details)&&(identical(other.director, director) || other.director == director)&&const DeepCollectionEquality().equals(other.urls, _urls)&&(identical(other.interactiveSpeed, interactiveSpeed) || other.interactiveSpeed == interactiveSpeed)&&const DeepCollectionEquality().equals(other.playHistory, _playHistory)&&const DeepCollectionEquality().equals(other.oHistory, _oHistory)&&const DeepCollectionEquality().equals(other.captions, _captions)&&const DeepCollectionEquality().equals(other.streams, _streams)&&const DeepCollectionEquality().equals(other.markers, _markers)&&const DeepCollectionEquality().equals(other.galleries, _galleries)&&const DeepCollectionEquality().equals(other.stashIds, _stashIds)&&const DeepCollectionEquality().equals(other.customFields, _customFields));
}


@override
int get hashCode {
    return Object.hash(runtimeType,card,details,director,const DeepCollectionEquality().hash(_urls),interactiveSpeed,const DeepCollectionEquality().hash(_playHistory),const DeepCollectionEquality().hash(_oHistory),const DeepCollectionEquality().hash(_captions),const DeepCollectionEquality().hash(_streams),const DeepCollectionEquality().hash(_markers),const DeepCollectionEquality().hash(_galleries),const DeepCollectionEquality().hash(_stashIds),const DeepCollectionEquality().hash(_customFields));
}

@override
String toString() {
    return 'SceneDetail(card: $card, details: $details, director: $director, urls: $urls, interactiveSpeed: $interactiveSpeed, playHistory: $playHistory, oHistory: $oHistory, captions: $captions, streams: $streams, markers: $markers, galleries: $galleries, stashIds: $stashIds, customFields: $customFields)';
}


}

/// @nodoc
abstract mixin class _$SceneDetailCopyWith<$Res> implements $SceneDetailCopyWith<$Res> {
  factory _$SceneDetailCopyWith(_SceneDetail value, $Res Function(_SceneDetail) _then) = __$SceneDetailCopyWithImpl;
@override @useResult
$Res call({
 SceneCard card, String? details, String? director, List<String> urls, int? interactiveSpeed, List<DateTime> playHistory, List<DateTime> oHistory, List<SceneCaption> captions, List<SceneStream> streams, List<SceneMarkerCard> markers, List<EntityRef> galleries, List<StashIdLink> stashIds, Map<String, dynamic> customFields
});


@override $SceneCardCopyWith<$Res> get card;

}
/// @nodoc
class __$SceneDetailCopyWithImpl<$Res>
    implements _$SceneDetailCopyWith<$Res> {
  __$SceneDetailCopyWithImpl(this._self, this._then);

  final _SceneDetail _self;
  final $Res Function(_SceneDetail) _then;

/// Create a copy of SceneDetail
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? card = null,Object? details = freezed,Object? director = freezed,Object? urls = null,Object? interactiveSpeed = freezed,Object? playHistory = null,Object? oHistory = null,Object? captions = null,Object? streams = null,Object? markers = null,Object? galleries = null,Object? stashIds = null,Object? customFields = null,}) {
  return _then(_SceneDetail(
card: null == card ? _self.card : card // ignore: cast_nullable_to_non_nullable
as SceneCard,details: freezed == details ? _self.details : details // ignore: cast_nullable_to_non_nullable
as String?,director: freezed == director ? _self.director : director // ignore: cast_nullable_to_non_nullable
as String?,urls: null == urls ? _self._urls : urls // ignore: cast_nullable_to_non_nullable
as List<String>,interactiveSpeed: freezed == interactiveSpeed ? _self.interactiveSpeed : interactiveSpeed // ignore: cast_nullable_to_non_nullable
as int?,playHistory: null == playHistory ? _self._playHistory : playHistory // ignore: cast_nullable_to_non_nullable
as List<DateTime>,oHistory: null == oHistory ? _self._oHistory : oHistory // ignore: cast_nullable_to_non_nullable
as List<DateTime>,captions: null == captions ? _self._captions : captions // ignore: cast_nullable_to_non_nullable
as List<SceneCaption>,streams: null == streams ? _self._streams : streams // ignore: cast_nullable_to_non_nullable
as List<SceneStream>,markers: null == markers ? _self._markers : markers // ignore: cast_nullable_to_non_nullable
as List<SceneMarkerCard>,galleries: null == galleries ? _self._galleries : galleries // ignore: cast_nullable_to_non_nullable
as List<EntityRef>,stashIds: null == stashIds ? _self._stashIds : stashIds // ignore: cast_nullable_to_non_nullable
as List<StashIdLink>,customFields: null == customFields ? _self._customFields : customFields // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,
  ));
}

/// Create a copy of SceneDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SceneCardCopyWith<$Res> get card {
  
  return $SceneCardCopyWith<$Res>(_self.card, (value) {
    return _then(_self.copyWith(card: value));
  });
}
}

// dart format on
