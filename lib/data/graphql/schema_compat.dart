import 'package:gql/ast.dart';

import 'schema_snapshot.dart';

/// Values put back for fields the server lacks, so the generated parsers
/// (written for the pinned v0.31.1 schema) keep working (D31,
/// COMPAT-RANGE §3.3). Only non-null fields need an entry: any other pruned
/// field comes back as null. Keyed by field name; the sprite values are the
/// server's own defaults.
const Map<String, Object> _nonNullDefaults = <String, Object>{
  'custom_fields': <String, dynamic>{},
  'organized': false,
  'o_counter': 0,
  'performer_count': 0,
  'stash_ids': <Object?>[],
  'urls': <Object?>[],
  'useCustomSpriteInterval': false,
  'spriteInterval': 30.0,
  'minimumSprites': 10,
  'maximumSprites': 500,
  'spriteScreenshotSize': 160,
};

/// Response key of the extra `career_length` selection added when a
/// v0.30.x server has no `career_start` / `career_end` (a rename, not a
/// drop: the older field is read and split).
const String _careerLengthAlias = 'champCompatCareerLength';

/// Default value filled in for a pruned field named [field].
Object? compatDefaultFor(String field) {
  final Object? v = _nonNullDefaults[field];
  // Fresh containers: callers may keep and mutate the parsed data.
  if (v is Map) return <String, dynamic>{};
  if (v is List) return <Object?>[];
  return v;
}

/// One operation document adapted to a server's schema.
class PreparedDocument {
  PreparedDocument._({
    required this.document,
    required this.changed,
    required this.fills,
    required this.variableTypes,
    required this.removedVariables,
    required this.dropped,
    required this.careerRename,
    required this.leaves,
    required this.rootType,
  });

  /// The document to send (the original instance when nothing changed).
  final DocumentNode document;
  final bool changed;

  /// Object type name -> response key -> value to insert when missing.
  final Map<String, Map<String, Object?>> fills;

  /// Variable name -> named input type, per the (pruned) document.
  final Map<String, String> variableTypes;

  /// Variables whose only uses were pruned away; never sent.
  final Set<String> removedVariables;

  /// `Type.field` selections removed, for logs and tests.
  final List<String> dropped;

  /// A `career_length` selection was added for missing career dates.
  final bool careerRename;

  /// Object type name -> response keys selected without a sub-selection.
  /// [SchemaCompat.fill] never walks into those values: a JSON scalar
  /// (`Map`, `Any`, e.g. the UI configuration) may hold objects with a
  /// `__typename` of their own that are not GraphQL objects.
  final Map<String, Set<String>> leaves;

  /// Root type of the (first) operation, for the untyped `data` map.
  final String rootType;

  bool get needsFill => fills.isNotEmpty || careerRename;
}

/// Adapts operations and variables to the schema of one server (D31,
/// COMPAT-RANGE §3.3, option A):
///
/// * [prepare] removes every field selection and argument the server does
///   not have (walking fragments with their type conditions), then any
///   fragment or variable left unused, because the server rejects unknown
///   fields, unused fragments and unused variables alike;
/// * [pruneVariables] drops input-object keys (filter criteria, input
///   fields) the server's input types do not have, at any depth;
/// * [fill] puts back pruned response keys with safe defaults, so the
///   generated `fromJson` of the pinned schema still parses.
///
/// Prepared documents are cached by identity (the generated documents are
/// constants, about 160 of them). On a server whose schema has everything
/// the app selects, [prepare] returns the original document and [fill] is
/// skipped, so the only per-request cost is the variable walk (a few dozen
/// map entries).
class SchemaCompat {
  SchemaCompat(this.schema);

  final SchemaSnapshot schema;

  final Map<DocumentNode, PreparedDocument> _cache =
      Map<DocumentNode, PreparedDocument>.identity();

  /// Bound on [_cache]; generated documents are far fewer.
  static const int _maxCached = 512;

  PreparedDocument prepare(DocumentNode document) {
    final PreparedDocument? hit = _cache[document];
    if (hit != null) return hit;
    if (_cache.length >= _maxCached) _cache.clear();
    return _cache[document] = _DocumentPruner(schema, document).run();
  }

  /// [variables] without keys the server does not know and without the
  /// variables [prepared] removed. Returns [variables] itself when nothing
  /// was dropped. [onDrop] gets each removed `Type.key`.
  Map<String, dynamic> pruneVariables(
    PreparedDocument prepared,
    Map<String, dynamic> variables, {
    void Function(String dropped)? onDrop,
  }) {
    bool changed = false;
    final Map<String, dynamic> out = <String, dynamic>{};
    for (final MapEntry<String, dynamic> e in variables.entries) {
      if (prepared.removedVariables.contains(e.key)) {
        changed = true;
        continue;
      }
      final String? type = prepared.variableTypes[e.key];
      final Object? pruned = type == null
          ? e.value
          : _pruneValue(e.value, type, onDrop);
      if (!identical(pruned, e.value)) changed = true;
      out[e.key] = pruned;
    }
    return changed ? out : variables;
  }

  Object? _pruneValue(
    Object? value,
    String type,
    void Function(String)? onDrop,
  ) {
    if (value is List) {
      bool changed = false;
      final List<Object?> out = <Object?>[
        for (final Object? v in value)
          () {
            final Object? p = _pruneValue(v, type, onDrop);
            if (!identical(p, v)) changed = true;
            return p;
          }(),
      ];
      return changed ? out : value;
    }
    if (value is! Map) return value;
    final Map<String, String>? fields = schema.inputFieldsOf(type);
    if (fields == null) return value; // scalar (Map/Any) or unknown type
    bool changed = false;
    final Map<String, dynamic> out = <String, dynamic>{};
    for (final MapEntry<Object?, Object?> e in value.entries) {
      final Object? key = e.key;
      final String? fieldType = key is String ? fields[key] : null;
      if (fieldType == null) {
        changed = true;
        onDrop?.call('$type.$key');
        continue;
      }
      final Object? p = _pruneValue(e.value, fieldType, onDrop);
      if (!identical(p, e.value)) changed = true;
      out[key as String] = p;
    }
    return changed ? out : value;
  }

  /// Response [data] with every pruned key of [prepared] put back (in
  /// place; nested maps are the decoded JSON of this one response).
  Map<String, dynamic>? fill(
    PreparedDocument prepared,
    Map<String, dynamic>? data,
  ) {
    if (data == null || !prepared.needsFill) return data;
    _fillNode(prepared, data, prepared.rootType);
    return data;
  }

  void _fillNode(PreparedDocument prepared, Object? node, [String? root]) {
    if (node is List) {
      for (final Object? v in node) {
        _fillNode(prepared, v);
      }
      return;
    }
    if (node is! Map) return;
    final Map<Object?, Object?> map = node;
    final Object? typename = map['__typename'] ?? root;
    if (typename is String) {
      if (prepared.careerRename && map.containsKey(_careerLengthAlias)) {
        final Object? raw = map.remove(_careerLengthAlias);
        final (String?, String?) career = splitCareerLength(
          raw is String ? raw : null,
        );
        map.putIfAbsent('career_start', () => career.$1);
        map.putIfAbsent('career_end', () => career.$2);
      }
      final Map<String, Object?>? fills = prepared.fills[typename];
      if (fills != null) {
        for (final MapEntry<String, Object?> f in fills.entries) {
          if (!map.containsKey(f.key)) {
            map[f.key] = f.value is Map || f.value is List
                ? compatDefaultFor(f.key)
                : f.value;
          }
        }
      }
    }
    final Set<String>? leaves = typename is String
        ? prepared.leaves[typename]
        : null;
    for (final MapEntry<Object?, Object?> e in map.entries) {
      final Object? v = e.value;
      if ((v is Map || v is List) && !(leaves?.contains(e.key) ?? false)) {
        _fillNode(prepared, v);
      }
    }
  }
}

/// Splits a free-text v0.30 `career_length` ("2010 - 2015", "2010-",
/// "2012") into start and end values. Anything else is kept whole as the
/// start. Empty input gives (null, null).
(String?, String?) splitCareerLength(String? raw) {
  final String t = (raw ?? '').trim();
  if (t.isEmpty) return (null, null);
  final RegExpMatch? m = RegExp(
    r'^(\d{4}(?:-\d{2}(?:-\d{2})?)?)?\s*(?:-|–|to)\s*(\d{4}(?:-\d{2}(?:-\d{2})?)?|present|now)?$',
    caseSensitive: false,
  ).firstMatch(t);
  if (m != null && (m.group(1) != null || m.group(2) != null)) {
    final String? end = m.group(2);
    return (
      m.group(1),
      end == null || RegExp(r'^\d').hasMatch(end) ? end : null,
    );
  }
  return (t, null);
}

/// One pass over one document.
class _DocumentPruner {
  _DocumentPruner(this.schema, this.document);

  final SchemaSnapshot schema;
  final DocumentNode document;

  final Map<String, Map<String, Object?>> _fills =
      <String, Map<String, Object?>>{};
  final List<String> _dropped = <String>[];
  bool _changed = false;
  bool _careerRename = false;
  final Map<String, Set<String>> _leaves = <String, Set<String>>{};
  String _rootType = '';

  /// Fragment name -> pruned definition (null = its type is missing).
  final Map<String, FragmentDefinitionNode?> _fragments =
      <String, FragmentDefinitionNode?>{};
  late final Map<String, FragmentDefinitionNode> _sourceFragments =
      <String, FragmentDefinitionNode>{
        for (final DefinitionNode d in document.definitions)
          if (d is FragmentDefinitionNode) d.name.value: d,
      };

  PreparedDocument run() {
    final List<OperationDefinitionNode> operations = <OperationDefinitionNode>[];
    for (final DefinitionNode d in document.definitions) {
      if (d is OperationDefinitionNode) {
        final String root = switch (d.type) {
          OperationType.query => schema.queryType,
          OperationType.mutation => schema.mutationType,
          OperationType.subscription => schema.subscriptionType,
        };
        if (_rootType.isEmpty) _rootType = root;
        final SelectionSetNode selections = _selectionSet(
          d.selectionSet,
          root,
        );
        operations.add(
          identical(selections, d.selectionSet)
              ? d
              : OperationDefinitionNode(
                  type: d.type,
                  name: d.name,
                  variableDefinitions: d.variableDefinitions,
                  directives: d.directives,
                  selectionSet: selections,
                ),
        );
      }
    }
    // Fragments still reachable from the operations (the server rejects
    // unused ones).
    final Set<String> used = <String>{};
    void collect(SelectionSetNode? s) {
      if (s == null) return;
      for (final SelectionNode n in s.selections) {
        switch (n) {
          case FieldNode():
            collect(n.selectionSet);
          case InlineFragmentNode():
            collect(n.selectionSet);
          case FragmentSpreadNode():
            if (used.add(n.name.value)) {
              collect(_fragments[n.name.value]?.selectionSet);
            }
        }
      }
    }

    for (final OperationDefinitionNode op in operations) {
      collect(op.selectionSet);
    }
    final List<FragmentDefinitionNode> fragments = <FragmentDefinitionNode>[
      for (final DefinitionNode d in document.definitions)
        if (d is FragmentDefinitionNode &&
            used.contains(d.name.value) &&
            _fragments[d.name.value] != null)
          _fragments[d.name.value]!,
    ];
    if (fragments.length !=
        document.definitions.whereType<FragmentDefinitionNode>().length) {
      _changed = true;
    }

    // Variables still used; unused ones are removed from the operation
    // and from every request's variables.
    final Set<String> removed = <String>{};
    final Map<String, String> types = <String, String>{};
    final List<OperationDefinitionNode> finalOps = <OperationDefinitionNode>[];
    for (final OperationDefinitionNode op in operations) {
      final Set<String> vars = <String>{};
      _variablesIn(op.selectionSet, vars, <String>{});
      for (final DirectiveNode d in op.directives) {
        _variablesInArgs(d.arguments, vars);
      }
      final List<VariableDefinitionNode> kept = <VariableDefinitionNode>[];
      for (final VariableDefinitionNode v in op.variableDefinitions) {
        final String name = v.variable.name.value;
        if (vars.contains(name)) {
          kept.add(v);
          types[name] = _namedTypeOf(v.type);
        } else {
          removed.add(name);
        }
      }
      finalOps.add(
        kept.length == op.variableDefinitions.length
            ? op
            : OperationDefinitionNode(
                type: op.type,
                name: op.name,
                variableDefinitions: kept,
                directives: op.directives,
                selectionSet: op.selectionSet,
              ),
      );
    }
    if (removed.isNotEmpty) _changed = true;
    return PreparedDocument._(
      document: _changed
          ? DocumentNode(definitions: <DefinitionNode>[...finalOps, ...fragments])
          : document,
      changed: _changed,
      fills: _fills,
      variableTypes: types,
      removedVariables: removed,
      dropped: _dropped,
      careerRename: _careerRename,
      leaves: _leaves,
      rootType: _rootType,
    );
  }

  FragmentDefinitionNode? _fragment(String name) {
    if (_fragments.containsKey(name)) return _fragments[name];
    final FragmentDefinitionNode? source = _sourceFragments[name];
    if (source == null) return _fragments[name] = null;
    final String type = source.typeCondition.on.name.value;
    if (!schema.hasType(type)) {
      _changed = true;
      _dropped.add('fragment $name on $type');
      return _fragments[name] = null;
    }
    // Guard against a (malformed) recursive fragment.
    _fragments[name] = source;
    final SelectionSetNode s = _selectionSet(source.selectionSet, type);
    return _fragments[name] = identical(s, source.selectionSet)
        ? source
        : FragmentDefinitionNode(
            name: source.name,
            typeCondition: source.typeCondition,
            directives: source.directives,
            selectionSet: s,
          );
  }

  void _recordFill(String parentType, String responseKey, String field) {
    _dropped.add('$parentType.$field');
    final Object? value = compatDefaultFor(field);
    for (final String t in schema.concreteTypesOf(parentType)) {
      _fills.putIfAbsent(t, () => <String, Object?>{})[responseKey] = value;
    }
  }

  SelectionSetNode _selectionSet(SelectionSetNode set, String parentType) {
    bool changed = false;
    bool careerAdded = false;
    final List<SelectionNode> out = <SelectionNode>[];
    for (final SelectionNode node in set.selections) {
      switch (node) {
        case FieldNode():
          final String name = node.name.value;
          if (name.startsWith('__')) {
            out.add(node);
            continue;
          }
          final SchemaFieldInfo? info = schema.field(parentType, name);
          final String key = node.alias?.value ?? name;
          if (info == null) {
            changed = true;
            _recordFill(parentType, key, name);
            if ((name == 'career_start' || name == 'career_end') &&
                !careerAdded &&
                schema.hasField(parentType, 'career_length')) {
              careerAdded = true;
              _careerRename = true;
              out.add(
                const FieldNode(
                  alias: NameNode(value: _careerLengthAlias),
                  name: NameNode(value: 'career_length'),
                ),
              );
            }
            continue;
          }
          final List<ArgumentNode> args = <ArgumentNode>[
            for (final ArgumentNode a in node.arguments)
              if (info.args.contains(a.name.value)) a,
          ];
          if (args.length != node.arguments.length) {
            changed = true;
            _dropped.add(
              '$parentType.$name(${node.arguments.where((ArgumentNode a) => !info.args.contains(a.name.value)).map((ArgumentNode a) => a.name.value).join(',')})',
            );
          }
          SelectionSetNode? sub = node.selectionSet;
          if (sub == null) {
            for (final String t in schema.concreteTypesOf(parentType)) {
              _leaves.putIfAbsent(t, () => <String>{}).add(key);
            }
          } else {
            final SelectionSetNode pruned = _selectionSet(sub, info.type);
            if (!identical(pruned, sub)) {
              changed = true;
              if (!_hasRealSelection(pruned)) {
                _recordFill(parentType, key, name);
                continue;
              }
              sub = pruned;
            }
          }
          out.add(
            identical(sub, node.selectionSet) &&
                    args.length == node.arguments.length
                ? node
                : FieldNode(
                    alias: node.alias,
                    name: node.name,
                    arguments: args,
                    directives: node.directives,
                    selectionSet: sub,
                  ),
          );
        case InlineFragmentNode():
          final String type = node.typeCondition?.on.name.value ?? parentType;
          if (!schema.hasType(type)) {
            changed = true;
            _dropped.add('... on $type');
            continue;
          }
          final SelectionSetNode pruned = _selectionSet(node.selectionSet, type);
          if (identical(pruned, node.selectionSet)) {
            out.add(node);
          } else {
            changed = true;
            out.add(
              InlineFragmentNode(
                typeCondition: node.typeCondition,
                directives: node.directives,
                selectionSet: pruned,
              ),
            );
          }
        case FragmentSpreadNode():
          if (_fragment(node.name.value) == null) {
            changed = true;
            continue;
          }
          out.add(node);
      }
    }
    if (!changed) return set;
    _changed = true;
    return SelectionSetNode(selections: out);
  }

  /// A selection set with more than `__typename` in it.
  static bool _hasRealSelection(SelectionSetNode s) => s.selections.any(
    (SelectionNode n) => !(n is FieldNode && n.name.value == '__typename'),
  );

  void _variablesIn(SelectionSetNode? s, Set<String> out, Set<String> seen) {
    if (s == null) return;
    for (final SelectionNode n in s.selections) {
      switch (n) {
        case FieldNode():
          _variablesInArgs(n.arguments, out);
          for (final DirectiveNode d in n.directives) {
            _variablesInArgs(d.arguments, out);
          }
          _variablesIn(n.selectionSet, out, seen);
        case InlineFragmentNode():
          for (final DirectiveNode d in n.directives) {
            _variablesInArgs(d.arguments, out);
          }
          _variablesIn(n.selectionSet, out, seen);
        case FragmentSpreadNode():
          for (final DirectiveNode d in n.directives) {
            _variablesInArgs(d.arguments, out);
          }
          if (seen.add(n.name.value)) {
            _variablesIn(_fragments[n.name.value]?.selectionSet, out, seen);
          }
      }
    }
  }

  static void _variablesInArgs(List<ArgumentNode> args, Set<String> out) {
    for (final ArgumentNode a in args) {
      _variablesInValue(a.value, out);
    }
  }

  static void _variablesInValue(ValueNode v, Set<String> out) {
    switch (v) {
      case VariableNode():
        out.add(v.name.value);
      case ListValueNode():
        for (final ValueNode x in v.values) {
          _variablesInValue(x, out);
        }
      case ObjectValueNode():
        for (final ObjectFieldNode f in v.fields) {
          _variablesInValue(f.value, out);
        }
      default:
        break;
    }
  }

  static String _namedTypeOf(TypeNode t) => switch (t) {
    NamedTypeNode() => t.name.value,
    ListTypeNode() => _namedTypeOf(t.type),
    _ => '',
  };
}
