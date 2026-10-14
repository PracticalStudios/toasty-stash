import 'dart:convert';

import '../../../data/models/settings/server_settings.dart';
import '../catalog/setting_definitions.dart';

/// Why a setting value cannot be saved. Widgets turn these into localized
/// messages; the domain never builds user-facing text.
sealed class FieldError {
  const FieldError();
}

final class RequiredError extends FieldError {
  const RequiredError();
}

final class NumberError extends FieldError {
  const NumberError({required this.decimal});
  final bool decimal;
}

final class OutOfRangeError extends FieldError {
  const OutOfRangeError(this.min, this.max);
  final num min;
  final num max;
}

final class FormatError extends FieldError {
  const FormatError();
}

final class RegexError extends FieldError {
  const RegexError();
}

/// Line [line] (1-based) of a list is not a valid regular expression.
final class RegexLineError extends FieldError {
  const RegexLineError(this.line);
  final int line;
}

/// Line [line] (1-based) of a list does not match the expected format.
final class ItemLineError extends FieldError {
  const ItemLineError(this.line);
  final int line;
}

final class JsonError extends FieldError {
  const JsonError();
}

final class DuplicateError extends FieldError {
  const DuplicateError();
}

/// Cross-field rules (checked on the values that would be on the server
/// after saving).
final class SpritesOrderError extends FieldError {
  const SpritesOrderError();
}

final class BlobsPathError extends FieldError {
  const BlobsPathError();
}

final class Md5NamingError extends FieldError {
  const Md5NamingError();
}

final class MenuEmptyError extends FieldError {
  const MenuEmptyError();
}

/// Converts between what an editor holds ("raw") and what the server stores
/// ("wire"). Numbers and lists are edited as text so an unfinished entry
/// (such as "1." or an empty line) is kept exactly as typed.
abstract final class FieldValues {
  /// Editor value for a server value.
  static Object? rawFromWire(ServerFieldDef def, Object? wire) {
    switch (def.kind) {
      case FieldKind.integer:
      case FieldKind.decimal:
        if (wire is num) return _formatNumber(wire);
        return wire?.toString() ?? '';
      case FieldKind.stringList:
        if (wire is List) return wire.map((Object? e) => '$e').join('\n');
        return '';
      case FieldKind.text:
      case FieldKind.path:
      case FieldKind.multiline:
      case FieldKind.readOnly:
        return wire?.toString() ?? '';
      case FieldKind.toggle:
        return wire == true;
      case FieldKind.choice:
        return wire?.toString();
      case FieldKind.libraryPaths:
        if (wire is List) {
          return <LibraryPath>[
            for (final Object? e in wire)
              if (e is Map) LibraryPath.fromJson(e),
          ];
        }
        return const <LibraryPath>[];
      case FieldKind.menuItems:
        if (wire is List) return wire.map((Object? e) => '$e').toList();
        return const <String>[];
    }
  }

  /// Server value for an editor value, or null when [raw] does not parse
  /// (validation reports why).
  static Object? wireFromRaw(ServerFieldDef def, Object? raw) {
    switch (def.kind) {
      case FieldKind.integer:
        return int.tryParse('${raw ?? ''}'.trim());
      case FieldKind.decimal:
        return double.tryParse('${raw ?? ''}'.trim());
      case FieldKind.stringList:
        return splitLines('${raw ?? ''}');
      case FieldKind.text:
      case FieldKind.path:
        return '${raw ?? ''}'.trim();
      case FieldKind.multiline:
      case FieldKind.readOnly:
        return '${raw ?? ''}';
      case FieldKind.toggle:
        return raw == true;
      case FieldKind.choice:
        return raw;
      case FieldKind.libraryPaths:
        return <Map<String, Object?>>[
          for (final LibraryPath p in (raw as List<LibraryPath>? ?? const []))
            p.toJson(),
        ];
      case FieldKind.menuItems:
        return List<String>.of(raw as List<String>? ?? const <String>[]);
    }
  }

  /// Non-empty trimmed lines.
  static List<String> splitLines(String text) => <String>[
    for (final String line in const LineSplitter().convert(text))
      if (line.trim().isNotEmpty) line.trim(),
  ];

  /// Whether [raw] differs from the server value [wire].
  static bool differs(ServerFieldDef def, Object? raw, Object? wire) {
    final Object? parsed = wireFromRaw(def, raw);
    if (parsed == null &&
        (def.kind == FieldKind.integer || def.kind == FieldKind.decimal)) {
      return true;
    }
    return !settingValuesEqual(parsed, _normalizeWire(def, wire));
  }

  static Object? _normalizeWire(ServerFieldDef def, Object? wire) =>
      switch (def.kind) {
        FieldKind.stringList =>
          wire is List ? wire.map((Object? e) => '$e').toList() : <String>[],
        FieldKind.toggle => wire == true,
        FieldKind.text ||
        FieldKind.path ||
        FieldKind.multiline => wire?.toString() ?? '',
        _ => wire,
      };

  /// Single-field validation of an editor value.
  static FieldError? validate(ServerFieldDef def, Object? raw) {
    switch (def.kind) {
      case FieldKind.integer:
      case FieldKind.decimal:
        final String text = '${raw ?? ''}'.trim();
        if (text.isEmpty) return const RequiredError();
        final num? n = def.kind == FieldKind.integer
            ? int.tryParse(text)
            : double.tryParse(text);
        if (n == null || (n is double && !n.isFinite)) {
          return NumberError(decimal: def.kind == FieldKind.decimal);
        }
        if ((def.min != null && n < def.min!) ||
            (def.max != null && n > def.max!)) {
          return OutOfRangeError(def.min ?? n, def.max ?? n);
        }
        return null;
      case FieldKind.text:
      case FieldKind.path:
        final String text = '${raw ?? ''}'.trim();
        if (text.isEmpty) return def.allowEmpty ? null : const RequiredError();
        if (def.pattern != null && !RegExp(def.pattern!).hasMatch(text)) {
          return const FormatError();
        }
        if (def.regex && !_compiles(text)) return const RegexError();
        return null;
      case FieldKind.multiline:
        final String text = '${raw ?? ''}';
        if (def.json && text.trim().isNotEmpty) {
          try {
            if (jsonDecode(text) is! Map) return const JsonError();
          } on FormatException {
            return const JsonError();
          }
        }
        return null;
      case FieldKind.stringList:
        final List<String> lines = splitLines('${raw ?? ''}');
        if (lines.isEmpty && !def.allowEmpty) return const RequiredError();
        for (int i = 0; i < lines.length; i++) {
          if (def.itemRegex && !_compiles(lines[i])) {
            return RegexLineError(i + 1);
          }
          if (def.itemPattern != null &&
              !RegExp(def.itemPattern!).hasMatch(lines[i])) {
            return ItemLineError(i + 1);
          }
        }
        if (lines.toSet().length != lines.length) return const DuplicateError();
        return null;
      case FieldKind.libraryPaths:
        final List<LibraryPath> paths =
            raw as List<LibraryPath>? ?? const <LibraryPath>[];
        if (paths.any((LibraryPath p) => p.path.trim().isEmpty)) {
          return const RequiredError();
        }
        final Set<String> seen = <String>{};
        for (final LibraryPath p in paths) {
          if (!seen.add(p.path.trim())) return const DuplicateError();
        }
        return null;
      case FieldKind.menuItems:
        final List<String> items = raw as List<String>? ?? const <String>[];
        return items.isEmpty ? const MenuEmptyError() : null;
      case FieldKind.toggle:
      case FieldKind.choice:
      case FieldKind.readOnly:
        return null;
    }
  }

  static bool _compiles(String pattern) {
    try {
      RegExp(pattern);
      return true;
    } on FormatException {
      return false;
    }
  }

  static String _formatNumber(num n) {
    if (n is int) return '$n';
    if (n == n.roundToDouble()) return n.toStringAsFixed(1);
    return '$n';
  }
}

/// Cross-field rules, evaluated on the values the server would hold after
/// saving ([valueOf] gives the edited value when present, else the server
/// value). Returns errors keyed by field id.
Map<String, FieldError> crossValidate(
  Object? Function(String fieldId) valueOf,
) {
  final Map<String, FieldError> errors = <String, FieldError>{};
  final Object? minSprites = valueOf('minimumSprites');
  final Object? maxSprites = valueOf('maximumSprites');
  if (valueOf('useCustomSpriteInterval') == true &&
      minSprites is num &&
      maxSprites is num &&
      minSprites > maxSprites) {
    errors['minimumSprites'] = const SpritesOrderError();
  }
  final Object? blobsPath = valueOf('blobsPath');
  if (valueOf('blobsStorage') == 'FILESYSTEM' &&
      (blobsPath == null || '$blobsPath'.trim().isEmpty)) {
    errors['blobsPath'] = const BlobsPathError();
  }
  if (valueOf('videoFileNamingAlgorithm') == 'MD5' &&
      valueOf('calculateMd5') != true) {
    errors['videoFileNamingAlgorithm'] = const Md5NamingError();
  }
  return errors;
}
