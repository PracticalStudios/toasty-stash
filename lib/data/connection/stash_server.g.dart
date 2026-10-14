// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stash_server.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_StashServer _$StashServerFromJson(Map<String, dynamic> json) => _StashServer(
  id: json['id'] as String,
  baseUrl: json['baseUrl'] as String,
  name: json['name'] as String,
  trustedCertSha256: json['trustedCertSha256'] as String?,
);

Map<String, dynamic> _$StashServerToJson(_StashServer instance) =>
    <String, dynamic>{
      'id': instance.id,
      'baseUrl': instance.baseUrl,
      'name': instance.name,
      'trustedCertSha256': instance.trustedCertSha256,
    };
