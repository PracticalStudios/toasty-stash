import 'package:gql/ast.dart';
import 'package:gql/language.dart' show parseString;

/// One output field of an object or interface type.
class SchemaFieldInfo {
  const SchemaFieldInfo(this.type, this.args);

  /// Named type (list and non-null wrappers removed).
  final String type;

  /// Argument names.
  final Set<String> args;
}

/// The parts of a server's GraphQL schema the compat layer needs (D31,
/// COMPAT-RANGE §3.1): which output fields each object/interface type has
/// (with their named types and argument names), which fields each input
/// type has, and which object types implement each interface.
///
/// Built from one introspection answer ([SchemaSnapshot.fromIntrospection]).
/// Memory is proportional to the schema: v0.31.1 has about 310 types and
/// 2,400 fields, well under 1 MB of sets and maps.
class SchemaSnapshot {
  SchemaSnapshot._(
    this.queryType,
    this.mutationType,
    this.subscriptionType,
    this._objects,
    this._inputs,
    this._implementations,
    this._typeNames,
  );

  final String queryType;
  final String mutationType;
  final String subscriptionType;
  final Map<String, Map<String, SchemaFieldInfo>> _objects;
  final Map<String, Map<String, String>> _inputs;
  final Map<String, Set<String>> _implementations;
  final Set<String> _typeNames;

  /// Whether any type (object, input, enum, scalar, ...) is named [name].
  bool hasType(String name) => _typeNames.contains(name);

  /// Field [field] of object/interface [type], or null when missing.
  SchemaFieldInfo? field(String type, String field) => _objects[type]?[field];

  bool hasField(String type, String field) =>
      _objects[type]?.containsKey(field) ?? false;

  /// Field names of object/interface [type] (empty when unknown).
  Set<String> fieldsOf(String type) =>
      _objects[type]?.keys.toSet() ?? const <String>{};

  /// Input fields of input type [type]: name -> named type. Null when the
  /// server has no such input type.
  Map<String, String>? inputFieldsOf(String type) => _inputs[type];

  bool hasInputField(String type, String field) =>
      _inputs[type]?.containsKey(field) ?? false;

  /// Object types that implement [type], plus [type] itself.
  Set<String> concreteTypesOf(String type) => <String>{
    type,
    ...?_implementations[type],
  };

  /// Whether [root] (`Query`/`Mutation`) has field [name] with argument
  /// [arg] (or just the field when [arg] is null).
  bool hasRootField(String root, String name, {String? arg}) {
    final SchemaFieldInfo? f = field(root, name);
    return f != null && (arg == null || f.args.contains(arg));
  }

  /// Format version of [toJson]; a stored snapshot of another format is
  /// ignored (re-probed).
  static const int jsonFormat = 1;

  /// Compact form for the on-disk probe cache (B2-8). Object fields are
  /// `name: [type, [args...]]`; input fields `name: type`.
  Map<String, Object?> toJson() => <String, Object?>{
    'format': jsonFormat,
    'query': queryType,
    'mutation': mutationType,
    'subscription': subscriptionType,
    'objects': <String, Object?>{
      for (final MapEntry<String, Map<String, SchemaFieldInfo>> t
          in _objects.entries)
        t.key: <String, Object?>{
          for (final MapEntry<String, SchemaFieldInfo> f in t.value.entries)
            f.key: <Object?>[f.value.type, f.value.args.toList()],
        },
    },
    'inputs': _inputs,
    'implementations': <String, Object?>{
      for (final MapEntry<String, Set<String>> e in _implementations.entries)
        e.key: e.value.toList(),
    },
    'types': _typeNames.toList(),
  };

  /// Reads [toJson]'s output; null when [json] is not a snapshot of the
  /// current format (a stale or damaged cache file).
  static SchemaSnapshot? tryFromJson(Object? json) {
    if (json is! Map || json['format'] != jsonFormat) return null;
    try {
      final Map<String, Map<String, SchemaFieldInfo>> objects =
          <String, Map<String, SchemaFieldInfo>>{
            for (final MapEntry<dynamic, dynamic> t
                in (json['objects'] as Map).entries)
              t.key as String: <String, SchemaFieldInfo>{
                for (final MapEntry<dynamic, dynamic> f
                    in (t.value as Map).entries)
                  f.key as String: SchemaFieldInfo(
                    (f.value as List)[0] as String,
                    <String>{
                      for (final Object? a in (f.value as List)[1] as List)
                        a! as String,
                    },
                  ),
              },
          };
      final Map<String, Map<String, String>> inputs =
          <String, Map<String, String>>{
            for (final MapEntry<dynamic, dynamic> t
                in (json['inputs'] as Map).entries)
              t.key as String: <String, String>{
                for (final MapEntry<dynamic, dynamic> f
                    in (t.value as Map).entries)
                  f.key as String: f.value as String,
              },
          };
      final Map<String, Set<String>> impls = <String, Set<String>>{
        for (final MapEntry<dynamic, dynamic> e
            in (json['implementations'] as Map).entries)
          e.key as String: <String>{
            for (final Object? n in e.value as List) n! as String,
          },
      };
      return SchemaSnapshot._(
        json['query'] as String,
        json['mutation'] as String,
        json['subscription'] as String,
        objects,
        inputs,
        impls,
        <String>{for (final Object? n in json['types'] as List) n! as String},
      );
    } on Object {
      return null;
    }
  }

  /// Parses the `__schema` object of [probeDocument]'s answer.
  factory SchemaSnapshot.fromIntrospection(Map<String, dynamic> schema) {
    final Map<String, Map<String, SchemaFieldInfo>> objects =
        <String, Map<String, SchemaFieldInfo>>{};
    final Map<String, Map<String, String>> inputs =
        <String, Map<String, String>>{};
    final Map<String, Set<String>> impls = <String, Set<String>>{};
    final Set<String> names = <String>{};
    for (final Object? t in (schema['types'] as List<Object?>? ?? const [])) {
      if (t is! Map) continue;
      final Object? name = t['name'];
      if (name is! String) continue;
      names.add(name);
      // Servers answer `fields: []` / `inputFields: []` for other kinds
      // (gqlgen does), so the kind decides which list is meaningful: an
      // empty input-field list on a scalar like `Map` must not read as
      // "an input type without fields".
      final Object? kind = t['kind'];
      final Object? fields = t['fields'];
      if (fields is List && (kind == 'OBJECT' || kind == 'INTERFACE')) {
        objects[name] = <String, SchemaFieldInfo>{
          for (final Object? f in fields)
            if (f is Map && f['name'] is String)
              f['name'] as String: SchemaFieldInfo(
                _namedType(f['type']) ?? '',
                <String>{
                  for (final Object? a in (f['args'] as List<Object?>? ?? const []))
                    if (a is Map && a['name'] is String) a['name'] as String,
                },
              ),
        };
      }
      final Object? inputFields = t['inputFields'];
      if (inputFields is List && kind == 'INPUT_OBJECT') {
        inputs[name] = <String, String>{
          for (final Object? f in inputFields)
            if (f is Map && f['name'] is String)
              f['name'] as String: _namedType(f['type']) ?? '',
        };
      }
      final Object? interfaces = t['interfaces'];
      if (interfaces is List) {
        for (final Object? i in interfaces) {
          if (i is Map && i['name'] is String) {
            impls.putIfAbsent(i['name'] as String, () => <String>{}).add(name);
          }
        }
      }
    }
    String rootName(String key, String fallback) {
      final Object? r = schema[key];
      return r is Map && r['name'] is String ? r['name'] as String : fallback;
    }

    return SchemaSnapshot._(
      rootName('queryType', 'Query'),
      rootName('mutationType', 'Mutation'),
      rootName('subscriptionType', 'Subscription'),
      objects,
      inputs,
      impls,
      names,
    );
  }

  static String? _namedType(Object? ref) {
    Object? t = ref;
    while (t is Map) {
      if (t['name'] is String) return t['name'] as String;
      t = t['ofType'];
    }
    return null;
  }
}

/// Introspection query of the schema probe (COMPAT-RANGE §3.1). Hand-written
/// because `__schema` is not part of the pinned schema the code generator
/// reads. About 200-300 KB of JSON for a v0.30/v0.31 server, once per
/// server version (cached, see `SchemaProbe`).
const String _probeSource = r'''
query ChampSchemaProbe {
  __schema {
    queryType { name }
    mutationType { name }
    subscriptionType { name }
    types {
      kind
      name
      fields(includeDeprecated: true) { name args { name } type { ...ChampTypeRef } }
      inputFields { name type { ...ChampTypeRef } }
      interfaces { name }
    }
  }
}

fragment ChampTypeRef on __Type {
  name
  ofType { name ofType { name ofType { name ofType { name } } } }
}
''';

/// Operation name of [probeDocument].
const String probeOperationName = 'ChampSchemaProbe';

/// The parsed probe query.
final DocumentNode probeDocument = parseString(_probeSource);
