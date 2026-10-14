// Custom scalar converters for the pinned Stash v0.31.1 schema.
// Referenced from build.yaml (graphql_codegen `scalars` option). Data layer only.
import 'package:http/http.dart' show MultipartFile;
export 'package:http/http.dart' show MultipartFile;

// Time: RFC3339 string -> DateTime. DateTime.parse normalizes offset times
// to UTC (the server's offset is not kept); display code converts with toLocal.
DateTime timeFromJson(dynamic v) => DateTime.parse(v as String);
String timeToJson(DateTime v) => v.toUtc().toIso8601String();

// Int64: JSON number -> int (Dart VM int is 64-bit; Android/desktop only).
int int64FromJson(dynamic v) =>
    v is int ? v : (v is num ? v.toInt() : int.parse(v as String));
dynamic int64ToJson(int v) => v;

// Map: String -> Any map.
Map<String, dynamic> mapFromJson(dynamic v) =>
    Map<String, dynamic>.from(v as Map);
dynamic mapToJson(Map<String, dynamic> v) => v;

// Any: arbitrary JSON value, passed through untouched.
Object anyFromJson(dynamic v) => v as Object;
dynamic anyToJson(Object v) => v;

// BoolMap: String -> bool map.
Map<String, bool> boolMapFromJson(dynamic v) =>
    (v as Map).map((k, e) => MapEntry(k as String, e as bool));
dynamic boolMapToJson(Map<String, bool> v) => v;

// PluginConfigMap: plugin id -> (String -> Any map).
Map<String, Map<String, dynamic>> pluginConfigMapFromJson(dynamic v) =>
    (v as Map).map((k, e) =>
        MapEntry(k as String, Map<String, dynamic>.from((e ?? const {}) as Map)));
dynamic pluginConfigMapToJson(Map<String, Map<String, dynamic>> v) => v;

// Upload: multipart file; returned as-is so graphql's HttpLink sends a multipart request.
MultipartFile uploadFromJson(dynamic v) =>
    throw UnsupportedError('Upload is input-only');
dynamic uploadToJson(MultipartFile v) => v;
