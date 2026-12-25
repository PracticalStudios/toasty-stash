// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stash_server.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ServerAddressEntry _$ServerAddressEntryFromJson(Map<String, dynamic> json) =>
    _ServerAddressEntry(
      baseUrl: json['baseUrl'] as String,
      trustedCertSha256: json['trustedCertSha256'] as String?,
      label: json['label'] as String?,
      lastGoodAt: json['lastGoodAt'] == null
          ? null
          : DateTime.parse(json['lastGoodAt'] as String),
      lastPrefix: json['lastPrefix'] as String?,
    );

Map<String, dynamic> _$ServerAddressEntryToJson(_ServerAddressEntry instance) =>
    <String, dynamic>{
      'baseUrl': instance.baseUrl,
      'trustedCertSha256': instance.trustedCertSha256,
      'label': instance.label,
      'lastGoodAt': instance.lastGoodAt?.toIso8601String(),
      'lastPrefix': instance.lastPrefix,
    };

_StashServer _$StashServerFromJson(Map<String, dynamic> json) => _StashServer(
  id: json['id'] as String,
  baseUrl: json['baseUrl'] as String,
  name: json['name'] as String,
  trustedCertSha256: json['trustedCertSha256'] as String?,
  more:
      (json['more'] as List<dynamic>?)
          ?.map((e) => ServerAddressEntry.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <ServerAddressEntry>[],
);

Map<String, dynamic> _$StashServerToJson(_StashServer instance) =>
    <String, dynamic>{
      'id': instance.id,
      'baseUrl': instance.baseUrl,
      'name': instance.name,
      'trustedCertSha256': instance.trustedCertSha256,
      'more': _entriesToJson(instance.more),
    };
