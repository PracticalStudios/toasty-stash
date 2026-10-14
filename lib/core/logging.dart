import 'dart:developer' as developer;

/// Redacting logger (SECURITY-PRIVACY §3): masks API keys, cookies, tokens,
/// passwords, JWTs, emails, URL userinfo, and absolute file paths. Never
/// logs raw credentials. No product analytics are attached (ADR-11) —
/// diagnostics only.
///
/// Injected through constructors and the session `loggerProvider`; the
/// top-level [logger] is only the default when nothing is injected.
class RedactingLogger {
  RedactingLogger({this.tag = 'StashChamp', this.enabled = true});

  final String tag;
  bool enabled;

  static const String _mask = '<redacted>';

  /// Characters that end a secret value or path: quotes, `,`, `}`, `&`,
  /// `;`, whitespace (used inside a negated character class).
  static const String _stop = r'''"',}&;\s''';

  static final List<(RegExp, String Function(Match))> _rules =
      <(RegExp, String Function(Match))>[
    // Cookie / Set-Cookie header lines: the whole value is secret.
    (
      RegExp(r'\b((?:set-)?cookie\s*:\s*)[^\r\n]*', caseSensitive: false),
      (Match m) => '${m[1]}$_mask',
    ),
    // Authorization header lines (Basic, Bearer, Digest, ...).
    (
      RegExp(r'\b(authorization\s*[:=]\s*)[^\r\n]*', caseSensitive: false),
      (Match m) => '${m[1]}$_mask',
    ),
    // URL userinfo: scheme://user:pass@host
    (
      RegExp(r'\b([a-z][a-z0-9+.\-]*://)[^/\s:@]+:[^/\s@]+@',
          caseSensitive: false),
      (Match m) => '${m[1]}$_mask@',
    ),
    // Bare JSON Web Tokens: header.payload.signature, base64url.
    (
      RegExp(r'\beyJ[A-Za-z0-9_\-]+\.[A-Za-z0-9_\-]+\.[A-Za-z0-9_\-]*'),
      (Match m) => _mask,
    ),
    // key=value, key: value, "key":"value", 'key': 'value', {key: value}.
    (
      RegExp(
          r'''(["']?)\b(apikey|api_key|api-key|x-api-key|access_token|'''
          r'''refresh_token|token|cookie|session|password|passwd|secret)\1'''
          r'''(\s*[=:]\s*)(["']?)[^''' '$_stop' r''']+\4''',
          caseSensitive: false),
      (Match m) => '${m[1]}${m[2]}${m[1]}${m[3]}${m[4]}$_mask${m[4]}',
    ),
    (
      RegExp(r'''\b(bearer\s+)[^\s&,;"']+''', caseSensitive: false),
      (Match m) => '${m[1]}$_mask',
    ),
    // Email addresses.
    (
      RegExp(r'[A-Za-z0-9._%+\-]+@[A-Za-z0-9\-]+(?:\.[A-Za-z0-9\-]+)*'
          r'\.[A-Za-z]{2,}'),
      (Match m) => '<email>',
    ),
    // Absolute POSIX paths under user/storage roots (not URL paths).
    (
      RegExp(
          r'(?<![\w:/.\-])/(?:home|Users|data|mnt|media|storage|sdcard|'
          r'Volumes|root|var/mobile|private/var)(?:/[^' '$_stop' r']*)?',
          caseSensitive: false),
      (Match m) => '<path>',
    ),
    // Windows drive paths (C:\..., D:/...).
    (
      RegExp(r'(?<![A-Za-z0-9])[A-Za-z]:[\\/][^' '$_stop' r']*'),
      (Match m) => '<path>',
    ),
    // Windows UNC paths (\\server\share\...).
    (
      RegExp(r'\\\\[^\\' '$_stop' r']+\\[^' '$_stop' r']*'),
      (Match m) => '<path>',
    ),
  ];

  String redact(String input) {
    var out = input;
    for (final (RegExp pattern, String Function(Match) replace) in _rules) {
      out = out.replaceAllMapped(pattern, replace);
    }
    return out;
  }

  void debug(String message) => _log('DEBUG', message);
  void info(String message) => _log('INFO', message);
  void warn(String message) => _log('WARN', message);
  void error(String message, [Object? cause]) =>
      _log('ERROR', cause == null ? message : '$message | ${cause.runtimeType}');

  void _log(String level, String message) {
    if (!enabled) return;
    developer.log('[$level] ${redact(message)}', name: tag);
  }
}

/// App-wide default, used only where no logger is injected.
final logger = RedactingLogger();
