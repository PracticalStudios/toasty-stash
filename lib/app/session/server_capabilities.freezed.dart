// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'server_capabilities.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RatingSystem {

 RatingSystemType get type; StarPrecision get starPrecision;
/// Create a copy of RatingSystem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RatingSystemCopyWith<RatingSystem> get copyWith => _$RatingSystemCopyWithImpl<RatingSystem>(this as RatingSystem, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RatingSystem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RatingSystem&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.starPrecision, _this.starPrecision) || other.starPrecision == _this.starPrecision));
}


@override
int get hashCode {
  final _this = this as RatingSystem;
  return Object.hash(runtimeType,_this.type,_this.starPrecision);
}

@override
String toString() {
  final _this = this as RatingSystem;
  return 'RatingSystem(type: ${_this.type}, starPrecision: ${_this.starPrecision})';
}


}

/// @nodoc
abstract mixin class $RatingSystemCopyWith<$Res>  {
  factory $RatingSystemCopyWith(RatingSystem value, $Res Function(RatingSystem) _then) = _$RatingSystemCopyWithImpl;
@useResult
$Res call({
 RatingSystemType type, StarPrecision starPrecision
});




}
/// @nodoc
class _$RatingSystemCopyWithImpl<$Res>
    implements $RatingSystemCopyWith<$Res> {
  _$RatingSystemCopyWithImpl(this._self, this._then);

  final RatingSystem _self;
  final $Res Function(RatingSystem) _then;

/// Create a copy of RatingSystem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? type = null,Object? starPrecision = null,}) {
  return _then(RatingSystem(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as RatingSystemType,starPrecision: null == starPrecision ? _self.starPrecision : starPrecision // ignore: cast_nullable_to_non_nullable
as StarPrecision,
  ));
}

}


/// Adds pattern-matching-related methods to [RatingSystem].
extension RatingSystemPatterns on RatingSystem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RatingSystem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RatingSystem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RatingSystem value)  $default,){
final _that = this;
switch (_that) {
case _RatingSystem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RatingSystem value)?  $default,){
final _that = this;
switch (_that) {
case _RatingSystem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( RatingSystemType type,  StarPrecision starPrecision)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RatingSystem() when $default != null:
return $default(_that.type,_that.starPrecision);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( RatingSystemType type,  StarPrecision starPrecision)  $default,) {final _that = this;
switch (_that) {
case _RatingSystem():
return $default(_that.type,_that.starPrecision);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( RatingSystemType type,  StarPrecision starPrecision)?  $default,) {final _that = this;
switch (_that) {
case _RatingSystem() when $default != null:
return $default(_that.type,_that.starPrecision);case _:
  return null;

}
}

}

/// @nodoc


class _RatingSystem implements RatingSystem {
  const _RatingSystem({this.type = RatingSystemType.stars, this.starPrecision = StarPrecision.full});
  

@override@JsonKey() final  RatingSystemType type;
@override@JsonKey() final  StarPrecision starPrecision;

/// Create a copy of RatingSystem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RatingSystemCopyWith<_RatingSystem> get copyWith => __$RatingSystemCopyWithImpl<_RatingSystem>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RatingSystem&&(identical(other.type, type) || other.type == type)&&(identical(other.starPrecision, starPrecision) || other.starPrecision == starPrecision));
}


@override
int get hashCode {
    return Object.hash(runtimeType,type,starPrecision);
}

@override
String toString() {
    return 'RatingSystem(type: $type, starPrecision: $starPrecision)';
}


}

/// @nodoc
abstract mixin class _$RatingSystemCopyWith<$Res> implements $RatingSystemCopyWith<$Res> {
  factory _$RatingSystemCopyWith(_RatingSystem value, $Res Function(_RatingSystem) _then) = __$RatingSystemCopyWithImpl;
@override @useResult
$Res call({
 RatingSystemType type, StarPrecision starPrecision
});




}
/// @nodoc
class __$RatingSystemCopyWithImpl<$Res>
    implements _$RatingSystemCopyWith<$Res> {
  __$RatingSystemCopyWithImpl(this._self, this._then);

  final _RatingSystem _self;
  final $Res Function(_RatingSystem) _then;

/// Create a copy of RatingSystem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? type = null,Object? starPrecision = null,}) {
  return _then(_RatingSystem(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as RatingSystemType,starPrecision: null == starPrecision ? _self.starPrecision : starPrecision // ignore: cast_nullable_to_non_nullable
as StarPrecision,
  ));
}


}

/// @nodoc
mixin _$ServerCapabilities {

 String? get serverVersion;/// Entities with `custom_fields` read/write support.
 Set<CustomFieldEntity> get customFields;/// `performerMerge` mutation exists.
 bool get performerMerge;/// `galleryCreate` stores `organized` (v0.30.0 ignores it, fixed in
/// v0.30.1 #6418).
 bool get galleryCreateOrganized;/// Tag tagger usable: at least one stash-box endpoint configured.
 bool get tagTagger;/// Deletes go to a trash folder (`general.deleteTrashPath` set) instead
/// of removing files permanently.
 bool get trashConfigured; SubscriptionTransport get subscriptionTransport;/// Server's streaming transcode cap (enum name), null when unset.
 String? get maxStreamingTranscodeSize;/// Folder browsing (`findFolders`) exists.
 bool get folderSidebar;/// Date fields accept year or year-month values.
 bool get partialDates; RatingSystem get ratingSystem;/// The probed schema; null when the probe did not run.
 SchemaSnapshot? get schema;/// Sort keys (`entity:key`) the server's release does not accept.
 Set<String> get unsupportedSorts;
/// Create a copy of ServerCapabilities
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ServerCapabilitiesCopyWith<ServerCapabilities> get copyWith => _$ServerCapabilitiesCopyWithImpl<ServerCapabilities>(this as ServerCapabilities, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ServerCapabilities;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ServerCapabilities&&(identical(other.serverVersion, _this.serverVersion) || other.serverVersion == _this.serverVersion)&&const DeepCollectionEquality().equals(other.customFields, _this.customFields)&&(identical(other.performerMerge, _this.performerMerge) || other.performerMerge == _this.performerMerge)&&(identical(other.galleryCreateOrganized, _this.galleryCreateOrganized) || other.galleryCreateOrganized == _this.galleryCreateOrganized)&&(identical(other.tagTagger, _this.tagTagger) || other.tagTagger == _this.tagTagger)&&(identical(other.trashConfigured, _this.trashConfigured) || other.trashConfigured == _this.trashConfigured)&&(identical(other.subscriptionTransport, _this.subscriptionTransport) || other.subscriptionTransport == _this.subscriptionTransport)&&(identical(other.maxStreamingTranscodeSize, _this.maxStreamingTranscodeSize) || other.maxStreamingTranscodeSize == _this.maxStreamingTranscodeSize)&&(identical(other.folderSidebar, _this.folderSidebar) || other.folderSidebar == _this.folderSidebar)&&(identical(other.partialDates, _this.partialDates) || other.partialDates == _this.partialDates)&&(identical(other.ratingSystem, _this.ratingSystem) || other.ratingSystem == _this.ratingSystem)&&(identical(other.schema, _this.schema) || other.schema == _this.schema)&&const DeepCollectionEquality().equals(other.unsupportedSorts, _this.unsupportedSorts));
}


@override
int get hashCode {
  final _this = this as ServerCapabilities;
  return Object.hash(runtimeType,_this.serverVersion,const DeepCollectionEquality().hash(_this.customFields),_this.performerMerge,_this.galleryCreateOrganized,_this.tagTagger,_this.trashConfigured,_this.subscriptionTransport,_this.maxStreamingTranscodeSize,_this.folderSidebar,_this.partialDates,_this.ratingSystem,_this.schema,const DeepCollectionEquality().hash(_this.unsupportedSorts));
}

@override
String toString() {
  final _this = this as ServerCapabilities;
  return 'ServerCapabilities(serverVersion: ${_this.serverVersion}, customFields: ${_this.customFields}, performerMerge: ${_this.performerMerge}, galleryCreateOrganized: ${_this.galleryCreateOrganized}, tagTagger: ${_this.tagTagger}, trashConfigured: ${_this.trashConfigured}, subscriptionTransport: ${_this.subscriptionTransport}, maxStreamingTranscodeSize: ${_this.maxStreamingTranscodeSize}, folderSidebar: ${_this.folderSidebar}, partialDates: ${_this.partialDates}, ratingSystem: ${_this.ratingSystem}, schema: ${_this.schema}, unsupportedSorts: ${_this.unsupportedSorts})';
}


}

/// @nodoc
abstract mixin class $ServerCapabilitiesCopyWith<$Res>  {
  factory $ServerCapabilitiesCopyWith(ServerCapabilities value, $Res Function(ServerCapabilities) _then) = _$ServerCapabilitiesCopyWithImpl;
@useResult
$Res call({
 String? serverVersion, Set<CustomFieldEntity> customFields, bool performerMerge, bool galleryCreateOrganized, bool tagTagger, bool trashConfigured, SubscriptionTransport subscriptionTransport, String? maxStreamingTranscodeSize, bool folderSidebar, bool partialDates, RatingSystem ratingSystem, SchemaSnapshot? schema, Set<String> unsupportedSorts
});


$RatingSystemCopyWith<$Res> get ratingSystem;

}
/// @nodoc
class _$ServerCapabilitiesCopyWithImpl<$Res>
    implements $ServerCapabilitiesCopyWith<$Res> {
  _$ServerCapabilitiesCopyWithImpl(this._self, this._then);

  final ServerCapabilities _self;
  final $Res Function(ServerCapabilities) _then;

/// Create a copy of ServerCapabilities
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? serverVersion = freezed,Object? customFields = null,Object? performerMerge = null,Object? galleryCreateOrganized = null,Object? tagTagger = null,Object? trashConfigured = null,Object? subscriptionTransport = null,Object? maxStreamingTranscodeSize = freezed,Object? folderSidebar = null,Object? partialDates = null,Object? ratingSystem = null,Object? schema = freezed,Object? unsupportedSorts = null,}) {
  return _then(ServerCapabilities(
serverVersion: freezed == serverVersion ? _self.serverVersion : serverVersion // ignore: cast_nullable_to_non_nullable
as String?,customFields: null == customFields ? _self.customFields : customFields // ignore: cast_nullable_to_non_nullable
as Set<CustomFieldEntity>,performerMerge: null == performerMerge ? _self.performerMerge : performerMerge // ignore: cast_nullable_to_non_nullable
as bool,galleryCreateOrganized: null == galleryCreateOrganized ? _self.galleryCreateOrganized : galleryCreateOrganized // ignore: cast_nullable_to_non_nullable
as bool,tagTagger: null == tagTagger ? _self.tagTagger : tagTagger // ignore: cast_nullable_to_non_nullable
as bool,trashConfigured: null == trashConfigured ? _self.trashConfigured : trashConfigured // ignore: cast_nullable_to_non_nullable
as bool,subscriptionTransport: null == subscriptionTransport ? _self.subscriptionTransport : subscriptionTransport // ignore: cast_nullable_to_non_nullable
as SubscriptionTransport,maxStreamingTranscodeSize: freezed == maxStreamingTranscodeSize ? _self.maxStreamingTranscodeSize : maxStreamingTranscodeSize // ignore: cast_nullable_to_non_nullable
as String?,folderSidebar: null == folderSidebar ? _self.folderSidebar : folderSidebar // ignore: cast_nullable_to_non_nullable
as bool,partialDates: null == partialDates ? _self.partialDates : partialDates // ignore: cast_nullable_to_non_nullable
as bool,ratingSystem: null == ratingSystem ? _self.ratingSystem : ratingSystem // ignore: cast_nullable_to_non_nullable
as RatingSystem,schema: freezed == schema ? _self.schema : schema // ignore: cast_nullable_to_non_nullable
as SchemaSnapshot?,unsupportedSorts: null == unsupportedSorts ? _self.unsupportedSorts : unsupportedSorts // ignore: cast_nullable_to_non_nullable
as Set<String>,
  ));
}
/// Create a copy of ServerCapabilities
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RatingSystemCopyWith<$Res> get ratingSystem {
  
  return $RatingSystemCopyWith<$Res>(_self.ratingSystem, (value) {
    return _then(_self.copyWith(ratingSystem: value));
  });
}
}


/// Adds pattern-matching-related methods to [ServerCapabilities].
extension ServerCapabilitiesPatterns on ServerCapabilities {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ServerCapabilities value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ServerCapabilities() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ServerCapabilities value)  $default,){
final _that = this;
switch (_that) {
case _ServerCapabilities():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ServerCapabilities value)?  $default,){
final _that = this;
switch (_that) {
case _ServerCapabilities() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? serverVersion,  Set<CustomFieldEntity> customFields,  bool performerMerge,  bool galleryCreateOrganized,  bool tagTagger,  bool trashConfigured,  SubscriptionTransport subscriptionTransport,  String? maxStreamingTranscodeSize,  bool folderSidebar,  bool partialDates,  RatingSystem ratingSystem,  SchemaSnapshot? schema,  Set<String> unsupportedSorts)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ServerCapabilities() when $default != null:
return $default(_that.serverVersion,_that.customFields,_that.performerMerge,_that.galleryCreateOrganized,_that.tagTagger,_that.trashConfigured,_that.subscriptionTransport,_that.maxStreamingTranscodeSize,_that.folderSidebar,_that.partialDates,_that.ratingSystem,_that.schema,_that.unsupportedSorts);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? serverVersion,  Set<CustomFieldEntity> customFields,  bool performerMerge,  bool galleryCreateOrganized,  bool tagTagger,  bool trashConfigured,  SubscriptionTransport subscriptionTransport,  String? maxStreamingTranscodeSize,  bool folderSidebar,  bool partialDates,  RatingSystem ratingSystem,  SchemaSnapshot? schema,  Set<String> unsupportedSorts)  $default,) {final _that = this;
switch (_that) {
case _ServerCapabilities():
return $default(_that.serverVersion,_that.customFields,_that.performerMerge,_that.galleryCreateOrganized,_that.tagTagger,_that.trashConfigured,_that.subscriptionTransport,_that.maxStreamingTranscodeSize,_that.folderSidebar,_that.partialDates,_that.ratingSystem,_that.schema,_that.unsupportedSorts);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? serverVersion,  Set<CustomFieldEntity> customFields,  bool performerMerge,  bool galleryCreateOrganized,  bool tagTagger,  bool trashConfigured,  SubscriptionTransport subscriptionTransport,  String? maxStreamingTranscodeSize,  bool folderSidebar,  bool partialDates,  RatingSystem ratingSystem,  SchemaSnapshot? schema,  Set<String> unsupportedSorts)?  $default,) {final _that = this;
switch (_that) {
case _ServerCapabilities() when $default != null:
return $default(_that.serverVersion,_that.customFields,_that.performerMerge,_that.galleryCreateOrganized,_that.tagTagger,_that.trashConfigured,_that.subscriptionTransport,_that.maxStreamingTranscodeSize,_that.folderSidebar,_that.partialDates,_that.ratingSystem,_that.schema,_that.unsupportedSorts);case _:
  return null;

}
}

}

/// @nodoc


class _ServerCapabilities extends ServerCapabilities {
  const _ServerCapabilities({this.serverVersion,  Set<CustomFieldEntity> customFields = const <CustomFieldEntity>{}, this.performerMerge = false, this.galleryCreateOrganized = false, this.tagTagger = false, this.trashConfigured = false, this.subscriptionTransport = SubscriptionTransport.poll, this.maxStreamingTranscodeSize, this.folderSidebar = false, this.partialDates = false, this.ratingSystem = const RatingSystem(), this.schema,  Set<String> unsupportedSorts = const <String>{}}): _customFields = customFields,_unsupportedSorts = unsupportedSorts,super._();
  

@override final  String? serverVersion;
/// Entities with `custom_fields` read/write support.
 final  Set<CustomFieldEntity> _customFields;
/// Entities with `custom_fields` read/write support.
@override@JsonKey() Set<CustomFieldEntity> get customFields {
  if (_customFields is EqualUnmodifiableSetView) return _customFields;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_customFields);
}

/// `performerMerge` mutation exists.
@override@JsonKey() final  bool performerMerge;
/// `galleryCreate` stores `organized` (v0.30.0 ignores it, fixed in
/// v0.30.1 #6418).
@override@JsonKey() final  bool galleryCreateOrganized;
/// Tag tagger usable: at least one stash-box endpoint configured.
@override@JsonKey() final  bool tagTagger;
/// Deletes go to a trash folder (`general.deleteTrashPath` set) instead
/// of removing files permanently.
@override@JsonKey() final  bool trashConfigured;
@override@JsonKey() final  SubscriptionTransport subscriptionTransport;
/// Server's streaming transcode cap (enum name), null when unset.
@override final  String? maxStreamingTranscodeSize;
/// Folder browsing (`findFolders`) exists.
@override@JsonKey() final  bool folderSidebar;
/// Date fields accept year or year-month values.
@override@JsonKey() final  bool partialDates;
@override@JsonKey() final  RatingSystem ratingSystem;
/// The probed schema; null when the probe did not run.
@override final  SchemaSnapshot? schema;
/// Sort keys (`entity:key`) the server's release does not accept.
 final  Set<String> _unsupportedSorts;
/// Sort keys (`entity:key`) the server's release does not accept.
@override@JsonKey() Set<String> get unsupportedSorts {
  if (_unsupportedSorts is EqualUnmodifiableSetView) return _unsupportedSorts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_unsupportedSorts);
}


/// Create a copy of ServerCapabilities
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ServerCapabilitiesCopyWith<_ServerCapabilities> get copyWith => __$ServerCapabilitiesCopyWithImpl<_ServerCapabilities>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ServerCapabilities&&(identical(other.serverVersion, serverVersion) || other.serverVersion == serverVersion)&&const DeepCollectionEquality().equals(other.customFields, _customFields)&&(identical(other.performerMerge, performerMerge) || other.performerMerge == performerMerge)&&(identical(other.galleryCreateOrganized, galleryCreateOrganized) || other.galleryCreateOrganized == galleryCreateOrganized)&&(identical(other.tagTagger, tagTagger) || other.tagTagger == tagTagger)&&(identical(other.trashConfigured, trashConfigured) || other.trashConfigured == trashConfigured)&&(identical(other.subscriptionTransport, subscriptionTransport) || other.subscriptionTransport == subscriptionTransport)&&(identical(other.maxStreamingTranscodeSize, maxStreamingTranscodeSize) || other.maxStreamingTranscodeSize == maxStreamingTranscodeSize)&&(identical(other.folderSidebar, folderSidebar) || other.folderSidebar == folderSidebar)&&(identical(other.partialDates, partialDates) || other.partialDates == partialDates)&&(identical(other.ratingSystem, ratingSystem) || other.ratingSystem == ratingSystem)&&(identical(other.schema, schema) || other.schema == schema)&&const DeepCollectionEquality().equals(other.unsupportedSorts, _unsupportedSorts));
}


@override
int get hashCode {
    return Object.hash(runtimeType,serverVersion,const DeepCollectionEquality().hash(_customFields),performerMerge,galleryCreateOrganized,tagTagger,trashConfigured,subscriptionTransport,maxStreamingTranscodeSize,folderSidebar,partialDates,ratingSystem,schema,const DeepCollectionEquality().hash(_unsupportedSorts));
}

@override
String toString() {
    return 'ServerCapabilities(serverVersion: $serverVersion, customFields: $customFields, performerMerge: $performerMerge, galleryCreateOrganized: $galleryCreateOrganized, tagTagger: $tagTagger, trashConfigured: $trashConfigured, subscriptionTransport: $subscriptionTransport, maxStreamingTranscodeSize: $maxStreamingTranscodeSize, folderSidebar: $folderSidebar, partialDates: $partialDates, ratingSystem: $ratingSystem, schema: $schema, unsupportedSorts: $unsupportedSorts)';
}


}

/// @nodoc
abstract mixin class _$ServerCapabilitiesCopyWith<$Res> implements $ServerCapabilitiesCopyWith<$Res> {
  factory _$ServerCapabilitiesCopyWith(_ServerCapabilities value, $Res Function(_ServerCapabilities) _then) = __$ServerCapabilitiesCopyWithImpl;
@override @useResult
$Res call({
 String? serverVersion, Set<CustomFieldEntity> customFields, bool performerMerge, bool galleryCreateOrganized, bool tagTagger, bool trashConfigured, SubscriptionTransport subscriptionTransport, String? maxStreamingTranscodeSize, bool folderSidebar, bool partialDates, RatingSystem ratingSystem, SchemaSnapshot? schema, Set<String> unsupportedSorts
});


@override $RatingSystemCopyWith<$Res> get ratingSystem;

}
/// @nodoc
class __$ServerCapabilitiesCopyWithImpl<$Res>
    implements _$ServerCapabilitiesCopyWith<$Res> {
  __$ServerCapabilitiesCopyWithImpl(this._self, this._then);

  final _ServerCapabilities _self;
  final $Res Function(_ServerCapabilities) _then;

/// Create a copy of ServerCapabilities
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? serverVersion = freezed,Object? customFields = null,Object? performerMerge = null,Object? galleryCreateOrganized = null,Object? tagTagger = null,Object? trashConfigured = null,Object? subscriptionTransport = null,Object? maxStreamingTranscodeSize = freezed,Object? folderSidebar = null,Object? partialDates = null,Object? ratingSystem = null,Object? schema = freezed,Object? unsupportedSorts = null,}) {
  return _then(_ServerCapabilities(
serverVersion: freezed == serverVersion ? _self.serverVersion : serverVersion // ignore: cast_nullable_to_non_nullable
as String?,customFields: null == customFields ? _self._customFields : customFields // ignore: cast_nullable_to_non_nullable
as Set<CustomFieldEntity>,performerMerge: null == performerMerge ? _self.performerMerge : performerMerge // ignore: cast_nullable_to_non_nullable
as bool,galleryCreateOrganized: null == galleryCreateOrganized ? _self.galleryCreateOrganized : galleryCreateOrganized // ignore: cast_nullable_to_non_nullable
as bool,tagTagger: null == tagTagger ? _self.tagTagger : tagTagger // ignore: cast_nullable_to_non_nullable
as bool,trashConfigured: null == trashConfigured ? _self.trashConfigured : trashConfigured // ignore: cast_nullable_to_non_nullable
as bool,subscriptionTransport: null == subscriptionTransport ? _self.subscriptionTransport : subscriptionTransport // ignore: cast_nullable_to_non_nullable
as SubscriptionTransport,maxStreamingTranscodeSize: freezed == maxStreamingTranscodeSize ? _self.maxStreamingTranscodeSize : maxStreamingTranscodeSize // ignore: cast_nullable_to_non_nullable
as String?,folderSidebar: null == folderSidebar ? _self.folderSidebar : folderSidebar // ignore: cast_nullable_to_non_nullable
as bool,partialDates: null == partialDates ? _self.partialDates : partialDates // ignore: cast_nullable_to_non_nullable
as bool,ratingSystem: null == ratingSystem ? _self.ratingSystem : ratingSystem // ignore: cast_nullable_to_non_nullable
as RatingSystem,schema: freezed == schema ? _self.schema : schema // ignore: cast_nullable_to_non_nullable
as SchemaSnapshot?,unsupportedSorts: null == unsupportedSorts ? _self._unsupportedSorts : unsupportedSorts // ignore: cast_nullable_to_non_nullable
as Set<String>,
  ));
}

/// Create a copy of ServerCapabilities
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RatingSystemCopyWith<$Res> get ratingSystem {
  
  return $RatingSystemCopyWith<$Res>(_self.ratingSystem, (value) {
    return _then(_self.copyWith(ratingSystem: value));
  });
}
}

// dart format on
