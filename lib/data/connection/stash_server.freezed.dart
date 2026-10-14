// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'stash_server.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$StashServer {

/// SHA-256 of the normalized address (see [ServerAddress.id]).
 String get id;/// Normalized base URL (`scheme://host:port/path`).
 String get baseUrl;/// User-facing label; defaults to the address.
 String get name;/// SHA-256 fingerprint (colon-separated uppercase hex) of a self-signed
/// certificate the user explicitly trusted for this server only (A5).
/// Null = system trust only. Revocable from the server list.
 String? get trustedCertSha256;
/// Create a copy of StashServer
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StashServerCopyWith<StashServer> get copyWith => _$StashServerCopyWithImpl<StashServer>(this as StashServer, _$identity);

  /// Serializes this StashServer to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as StashServer;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StashServer&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.baseUrl, _this.baseUrl) || other.baseUrl == _this.baseUrl)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.trustedCertSha256, _this.trustedCertSha256) || other.trustedCertSha256 == _this.trustedCertSha256));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as StashServer;
  return Object.hash(runtimeType,_this.id,_this.baseUrl,_this.name,_this.trustedCertSha256);
}

@override
String toString() {
  final _this = this as StashServer;
  return 'StashServer(id: ${_this.id}, baseUrl: ${_this.baseUrl}, name: ${_this.name}, trustedCertSha256: ${_this.trustedCertSha256})';
}


}

/// @nodoc
abstract mixin class $StashServerCopyWith<$Res>  {
  factory $StashServerCopyWith(StashServer value, $Res Function(StashServer) _then) = _$StashServerCopyWithImpl;
@useResult
$Res call({
 String id, String baseUrl, String name, String? trustedCertSha256
});




}
/// @nodoc
class _$StashServerCopyWithImpl<$Res>
    implements $StashServerCopyWith<$Res> {
  _$StashServerCopyWithImpl(this._self, this._then);

  final StashServer _self;
  final $Res Function(StashServer) _then;

/// Create a copy of StashServer
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? baseUrl = null,Object? name = null,Object? trustedCertSha256 = freezed,}) {
  return _then(StashServer(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,baseUrl: null == baseUrl ? _self.baseUrl : baseUrl // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,trustedCertSha256: freezed == trustedCertSha256 ? _self.trustedCertSha256 : trustedCertSha256 // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [StashServer].
extension StashServerPatterns on StashServer {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StashServer value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StashServer() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StashServer value)  $default,){
final _that = this;
switch (_that) {
case _StashServer():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StashServer value)?  $default,){
final _that = this;
switch (_that) {
case _StashServer() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String baseUrl,  String name,  String? trustedCertSha256)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StashServer() when $default != null:
return $default(_that.id,_that.baseUrl,_that.name,_that.trustedCertSha256);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String baseUrl,  String name,  String? trustedCertSha256)  $default,) {final _that = this;
switch (_that) {
case _StashServer():
return $default(_that.id,_that.baseUrl,_that.name,_that.trustedCertSha256);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String baseUrl,  String name,  String? trustedCertSha256)?  $default,) {final _that = this;
switch (_that) {
case _StashServer() when $default != null:
return $default(_that.id,_that.baseUrl,_that.name,_that.trustedCertSha256);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _StashServer extends StashServer {
  const _StashServer({required this.id, required this.baseUrl, required this.name, this.trustedCertSha256}): super._();
  factory _StashServer.fromJson(Map<String, dynamic> json) => _$StashServerFromJson(json);

/// SHA-256 of the normalized address (see [ServerAddress.id]).
@override final  String id;
/// Normalized base URL (`scheme://host:port/path`).
@override final  String baseUrl;
/// User-facing label; defaults to the address.
@override final  String name;
/// SHA-256 fingerprint (colon-separated uppercase hex) of a self-signed
/// certificate the user explicitly trusted for this server only (A5).
/// Null = system trust only. Revocable from the server list.
@override final  String? trustedCertSha256;

/// Create a copy of StashServer
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StashServerCopyWith<_StashServer> get copyWith => __$StashServerCopyWithImpl<_StashServer>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$StashServerToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StashServer&&(identical(other.id, id) || other.id == id)&&(identical(other.baseUrl, baseUrl) || other.baseUrl == baseUrl)&&(identical(other.name, name) || other.name == name)&&(identical(other.trustedCertSha256, trustedCertSha256) || other.trustedCertSha256 == trustedCertSha256));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,baseUrl,name,trustedCertSha256);
}

@override
String toString() {
    return 'StashServer(id: $id, baseUrl: $baseUrl, name: $name, trustedCertSha256: $trustedCertSha256)';
}


}

/// @nodoc
abstract mixin class _$StashServerCopyWith<$Res> implements $StashServerCopyWith<$Res> {
  factory _$StashServerCopyWith(_StashServer value, $Res Function(_StashServer) _then) = __$StashServerCopyWithImpl;
@override @useResult
$Res call({
 String id, String baseUrl, String name, String? trustedCertSha256
});




}
/// @nodoc
class __$StashServerCopyWithImpl<$Res>
    implements _$StashServerCopyWith<$Res> {
  __$StashServerCopyWithImpl(this._self, this._then);

  final _StashServer _self;
  final $Res Function(_StashServer) _then;

/// Create a copy of StashServer
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? baseUrl = null,Object? name = null,Object? trustedCertSha256 = freezed,}) {
  return _then(_StashServer(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,baseUrl: null == baseUrl ? _self.baseUrl : baseUrl // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,trustedCertSha256: freezed == trustedCertSha256 ? _self.trustedCertSha256 : trustedCertSha256 // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
