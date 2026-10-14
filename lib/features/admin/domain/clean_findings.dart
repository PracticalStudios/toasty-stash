import '../../../data/models/admin/server_activity.dart';
import '../../../data/models/admin/server_tasks.dart';

/// What the Clean check (Stash's dry run) found, read from the server's
/// log (D105.5, D105 screen 6). Line formats from Stash's
/// `pkg/file/clean.go` and `internal/manager/task_clean.go`:
///
/// * `File not found. Marking to clean: "<path>"`, `Folder not found. …`,
///   `File matched regex. …`, `Folder is excluded …`,
///   `Invalid symlink. …` (all ending the same way, plain quotes);
/// * `Marking contained file "<path>" to clean` / `… folder …` (zip
///   contents; Go `%q` quoting, so backslashes come doubled);
/// * `Gallery has 0 images. Marking to clean: <gallery name>` (a name,
///   not a path);
/// * `Starting cleaning of tracked files` first and `Finished Cleaning (…)`
///   last: seeing both proves the log caught the whole run.

/// One entry the dry run would remove.
class CleanEntry {
  const CleanEntry(this.path, {this.folder = false, this.contained = false});
  final String path;

  /// A folder record (its files and sub-folders go with it).
  final bool folder;

  /// Inside a zip file ("Marking contained … to clean").
  final bool contained;

  @override
  bool operator ==(Object other) =>
      other is CleanEntry &&
      other.path == path &&
      other.folder == folder &&
      other.contained == contained;

  @override
  int get hashCode => Object.hash(path, folder, contained);
}

final RegExp _marking = RegExp(r'^(.*?)Marking to clean:\s*(.*)$');
final RegExp _contained = RegExp(
  r'^Marking contained (file|folder) (".*") to clean$',
);
const String _galleryPrefix = 'Gallery has 0 images.';
const String _startLine = 'Starting cleaning of tracked files';
const String _endPrefix = 'Finished Cleaning';

/// Undoes Go's `%q` quoting (`"C:\\a \"b\""` -> `C:\a "b"`).
String _unquoteGo(String q) {
  final String s = q.substring(1, q.length - 1);
  final StringBuffer out = StringBuffer();
  for (int i = 0; i < s.length; i++) {
    final String c = s[i];
    if (c == r'\' && i + 1 < s.length) {
      final String n = s[++i];
      out.write(switch (n) {
        'n' => '\n',
        't' => '\t',
        _ => n,
      });
    } else {
      out.write(c);
    }
  }
  return out.toString();
}

/// The entry of a "Marking … to clean" line (not the empty-gallery line),
/// or null for any other line.
CleanEntry? cleanEntryOf(String message) {
  final String m = message.trim();
  if (m.startsWith(_galleryPrefix)) return null;
  final RegExpMatch? z = _contained.firstMatch(m);
  if (z != null) {
    final String p = _unquoteGo(z.group(2)!);
    return p.isEmpty
        ? null
        : CleanEntry(p, folder: z.group(1) == 'folder', contained: true);
  }
  final RegExpMatch? k = _marking.firstMatch(m);
  if (k == null) return null;
  String p = k.group(2)!.trim();
  if (p.length >= 2 && p.startsWith('"') && p.endsWith('"')) {
    p = p.substring(1, p.length - 1);
  }
  if (p.isEmpty) return null;
  return CleanEntry(p, folder: k.group(1)!.trimLeft().startsWith('Folder'));
}

/// The path of a marking line; see [cleanEntryOf].
String? cleanPathOf(String message) => cleanEntryOf(message)?.path;

/// What the dry run's own log lines say.
class CleanLog {
  const CleanLog({
    required this.entries,
    required this.emptyGalleries,
    required this.sawStart,
    required this.sawEnd,
  });

  /// Files and folders it would remove, without duplicates, in log order.
  final List<CleanEntry> entries;

  /// Galleries with no images it would remove (named, not paths).
  final int emptyGalleries;

  /// The run's first and last lines arrived: nothing was lost at the
  /// edges.
  final bool sawStart;
  final bool sawEnd;

  bool get complete => sawStart && sawEnd;

  /// Everything the check counted.
  int get total => entries.length + emptyGalleries;
}

/// Reads the check job's lines: those logged from [start] to [end] plus
/// [slack]. Stash runs one job at a time, so they are the check's own.
///
/// O(L) for L lines; memory O(E) for E entries found.
CleanLog readCleanLog(
  Iterable<ServerLogLine> lines, {
  required DateTime start,
  required DateTime end,
  Duration slack = const Duration(seconds: 1),
}) {
  final DateTime until = end.add(slack);
  final Set<String> seen = <String>{};
  final List<CleanEntry> out = <CleanEntry>[];
  int galleries = 0;
  bool sawStart = false;
  bool sawEnd = false;
  for (final ServerLogLine l in lines) {
    if (l.time.isBefore(start) || l.time.isAfter(until)) continue;
    final String m = l.message.trim();
    if (m == _startLine) sawStart = true;
    if (m.startsWith(_endPrefix)) sawEnd = true;
    if (m.startsWith(_galleryPrefix) && m.contains('Marking to clean')) {
      galleries++;
      continue;
    }
    final CleanEntry? e = cleanEntryOf(m);
    if (e != null && seen.add(e.path)) out.add(e);
  }
  return CleanLog(
    entries: out,
    emptyGalleries: galleries,
    sawStart: sawStart,
    sawEnd: sawEnd,
  );
}

/// Paths of [lines] marked to clean (see [readCleanLog]).
List<String> cleanPathsIn(
  Iterable<ServerLogLine> lines, {
  required DateTime start,
  required DateTime end,
  Duration slack = const Duration(seconds: 1),
}) => <String>[
  for (final CleanEntry e in readCleanLog(
    lines,
    start: start,
    end: end,
    slack: slack,
  ).entries)
    e.path,
];

// ---------------------------------------------------------------------------
// Server paths. On a Windows server paths are compared without case and with
// either slash. D105 r4 P3-3: the server's kind is decided once from its
// library folders ([serverIsWindows]) and passed as `windows`; only when a
// caller has no library folders (null) is it guessed per path (drive
// letter, UNC or any backslash).
// ---------------------------------------------------------------------------

bool _windowsy(String path, [bool? windows]) =>
    windows ?? (path.contains(r'\') || RegExp(r'^[A-Za-z]:').hasMatch(path));

/// [path] in one spelling: no trailing separator (a bare root such as `/`,
/// `C:\` or `\\host\share` keeps its own form), lower case with
/// backslashes when Windows-like. `C:` becomes `c:\`.
String normalizeServerPath(String path, {bool? windows}) {
  final bool win = _windowsy(path, windows);
  String p = win ? path.replaceAll('/', r'\').toLowerCase() : path;
  final String sep = win ? r'\' : '/';
  if (win && RegExp(r'^[a-z]:$').hasMatch(p)) return '$p\\';
  while (p.length > 1 && p.endsWith(sep)) {
    final String cut = p.substring(0, p.length - 1);
    if (win && RegExp(r'^[a-z]:$').hasMatch(cut)) break;
    if (win && cut == r'\') break;
    p = cut;
  }
  return p;
}

/// Same folder on the server.
bool sameServerPath(String a, String b, {bool? windows}) =>
    normalizeServerPath(a, windows: windows) ==
    normalizeServerPath(b, windows: windows);

/// [child] is [parent] or inside it (`/data/video` is not inside
/// `/data/videos`, nor the other way round).
bool isWithinServerPath(String child, String parent, {bool? windows}) {
  final String c = normalizeServerPath(child, windows: windows);
  final String p = normalizeServerPath(parent, windows: windows);
  if (c == p) return true;
  final bool win = windows ?? (_windowsy(parent) || _windowsy(child));
  final String sep = win ? r'\' : '/';
  return c.startsWith(p.endsWith(sep) ? p : '$p$sep');
}

/// [child] is inside [parent] and not the same folder.
bool isStrictlyWithinServerPath(String child, String parent, {bool? windows}) =>
    !sameServerPath(child, parent, windows: windows) &&
    isWithinServerPath(child, parent, windows: windows);

/// The folder holding [path] as the server spells it, or null at a root
/// (`/`, `C:\`, `\\host\share`).
String? serverParentOf(String path, {bool? windows}) {
  final bool win = _windowsy(path, windows);
  String p = win ? path.replaceAll('/', r'\') : path;
  final String sep = win ? r'\' : '/';
  while (p.length > 1 && p.endsWith(sep)) {
    p = p.substring(0, p.length - 1);
  }
  if (win && RegExp(r'^[A-Za-z]:$').hasMatch(p)) return null;
  if (win && p.startsWith(r'\\')) {
    // \\host\share is the root of a share.
    final List<String> parts = p
        .substring(2)
        .split(r'\')
        .where((String s) => s.isNotEmpty)
        .toList();
    if (parts.length <= 2) return null;
  }
  final int i = p.lastIndexOf(sep);
  if (i < 0) return null;
  if (i == 0) return p.length > 1 ? sep : null;
  final String up = p.substring(0, i);
  if (win && RegExp(r'^[A-Za-z]:$').hasMatch(up)) return '$up\\';
  return up;
}

/// Library folders a task on [scope] touches: all of [libraryFolders] for
/// the whole library, else those that hold a chosen folder or sit inside
/// one.
List<String> libraryFoldersIn(TaskScope scope, List<String> libraryFolders) {
  final bool win = serverIsWindows(libraryFolders);
  return switch (scope) {
    WholeLibraryScope() => List<String>.of(libraryFolders),
    ChosenFoldersScope(:final List<String> folders) => <String>[
      for (final String root in libraryFolders)
        if (folders.any(
          (String f) =>
              isWithinServerPath(f, root, windows: win) ||
              isWithinServerPath(root, f, windows: win),
        ))
          root,
    ],
  };
}

/// The folders a Clean on [scope] must find connected: the library folders
/// it touches plus, for chosen folders, the chosen folders themselves.
List<String> scopeFoldersOf(TaskScope scope, List<String> libraryFolders) {
  final List<String> out = libraryFoldersIn(scope, libraryFolders);
  final bool win = serverIsWindows(libraryFolders);
  if (scope case ChosenFoldersScope(:final List<String> folders)) {
    for (final String f in folders) {
      if (!out.any((String o) => sameServerPath(o, f, windows: win))) {
        out.add(f);
      }
    }
  }
  return out;
}

/// Folders whose tracked files the Clean guard counts (review r2): every
/// scope folder, every folder the check marked, and the folder of every
/// file it marked; without folders inside a marked folder (that folder
/// already covers them). Zip contents are left out (their zip is the
/// file that counts). Keyed by normalized path, in first-seen order.
List<String> countTargets(
  List<String> scopeFolders,
  List<CleanEntry> entries, {
  bool? windows,
}) {
  final List<CleanEntry> own = <CleanEntry>[
    for (final CleanEntry e in entries)
      if (!e.contained) e,
  ];
  final List<String> markedFolders = <String>[
    for (final CleanEntry e in own)
      if (e.folder) e.path,
  ];
  final Map<String, String> out = <String, String>{};
  void add(String f) {
    if (markedFolders.any(
      (String m) => isStrictlyWithinServerPath(f, m, windows: windows),
    )) {
      return;
    }
    out.putIfAbsent(normalizeServerPath(f, windows: windows), () => f);
  }

  scopeFolders.forEach(add);
  markedFolders.forEach(add);
  for (final CleanEntry e in own) {
    if (e.folder) continue;
    final String? parent = serverParentOf(e.path, windows: windows);
    if (parent != null) add(parent);
  }
  return out.values.toList();
}

/// Folders that look like a disconnected drive (-> entries of the check
/// inside each), or null when it cannot be told (refused).
///
/// A folder counts as disconnected (review r2) when:
/// * it is a scope folder ([scopeFolders]) the check marked; or
/// * the check would remove every file Stash tracks in it or below
///   ([fileCounts], files outside zips; the check's file entries outside
///   zips are compared). This catches a folder or drive that is gone, an
///   empty mount point, a mount point that vanished inside a library
///   folder, and files lying flat in a mount, without flagging a folder
///   where only some files are gone (a folder with no sub-folders is not
///   suspicious by itself).
///
/// A missing count, or one the server did not answer, gives null.
/// Folders inside another flagged folder are left out (the outer one
/// names the drive).
Map<String, int>? disconnectedFolders({
  required List<String> scopeFolders,
  required List<CleanEntry> entries,
  required Map<String, int?> fileCounts,
  bool? windows,
}) {
  int inside(String f) => entries
      .where((CleanEntry e) => isWithinServerPath(e.path, f, windows: windows))
      .length;
  final Map<String, int> out = <String, int>{};
  for (final String f in scopeFolders) {
    if (entries.any(
      (CleanEntry e) => sameServerPath(e.path, f, windows: windows),
    )) {
      out[f] = inside(f);
    }
  }
  for (final String f in countTargets(
    scopeFolders,
    entries,
    windows: windows,
  )) {
    if (!fileCounts.containsKey(f)) return null;
    final int? tracked = fileCounts[f];
    if (tracked == null) return null;
    final int gone = entries
        .where(
          (CleanEntry e) =>
              !e.folder &&
              !e.contained &&
              isWithinServerPath(e.path, f, windows: windows),
        )
        .length;
    // r3-P2-1: fewer tracked files than the check marked means the count
    // did not see what Stash cleans: cannot be told, refused.
    if (gone > tracked) return null;
    if (tracked > 0 && gone >= tracked) out.putIfAbsent(f, () => inside(f));
  }
  final List<String> keys = out.keys.toList();
  return <String, int>{
    for (final String k in keys)
      if (!keys.any(
        (String o) =>
            o != k && isStrictlyWithinServerPath(k, o, windows: windows),
      ))
        k: out[k]!,
  };
}

/// D107: whether [path] is one of [libraryFolders] or inside one (the only
/// folders a task may be scoped to). A blank path or library folder never
/// matches.
bool isInsideLibrary(String path, List<String> libraryFolders) {
  final bool win = serverIsWindows(libraryFolders);
  return path.trim().isNotEmpty &&
      !hasDotSegment(path) &&
      libraryFolders.any(
        (String root) =>
            root.trim().isNotEmpty &&
            isWithinServerPath(path, root, windows: win),
      );
}

/// Whether [path] has a `.` or `..` segment (never accepted as a task
/// folder, D107: server listings never produce them).
bool hasDotSegment(String path) =>
    path.split(RegExp(r'[\\/]')).any((String seg) => seg == '.' || seg == '..');

/// r3-P2-2: folders of check entries that lie outside every chosen folder
/// of [scope] (by the app's path rules), without duplicates, in log order.
/// Empty for the whole library. Stash selects what to clean with SQL
/// `LIKE 'P/%'`, where `_` and `%` are wildcards and case is ignored, so
/// a chosen `/data/clip_01` also reaches `/data/clipX01` and
/// `/data/Clip_01`; the phone refuses such a Clean.
List<String> entriesOutsideScope(
  TaskScope scope,
  List<CleanEntry> entries, {
  bool? windows,
}) {
  if (scope is! ChosenFoldersScope) return const <String>[];
  final Map<String, String> out = <String, String>{};
  for (final CleanEntry e in entries) {
    if (scope.folders.any(
      (String f) => isWithinServerPath(e.path, f, windows: windows),
    )) {
      continue;
    }
    final String folder = e.folder
        ? e.path
        : (serverParentOf(e.path, windows: windows) ?? e.path);
    out.putIfAbsent(
      normalizeServerPath(folder, windows: windows),
      () => folder,
    );
  }
  return out.values.toList();
}

/// D105 r5 P2-A: whether some path that starts with [subject] could match
/// the SQL `LIKE` [pattern] (as SQLite runs it without an ESCAPE clause:
/// `%` = any run of characters, `_` = any one character, ASCII letters
/// compared without case). Used to find a folder whose contents Stash's
/// path filter would reach: [subject] is the folder plus a separator.
///
/// Works on Unicode code points, as SQLite's `_` matches one character
/// (r7 P3-4: an emoji is one character, two UTF-16 units).
///
/// O(|pattern| x |subject|).
bool likePrefixCouldMatch(String patternText, String subjectText) {
  final List<int> pattern = patternText.runes.toList();
  final List<int> subject = subjectText.runes.toList();
  const int percent = 0x25;
  const int underscore = 0x5F;
  Set<int> close(Iterable<int> from) {
    final Set<int> out = <int>{};
    for (int p in from) {
      out.add(p);
      while (p < pattern.length && pattern[p] == percent) {
        out.add(++p);
      }
    }
    return out;
  }

  bool same(int x, int y) {
    if (x == y) return true;
    int lower(int c) => c >= 65 && c <= 90 ? c + 32 : c;
    return x < 128 && y < 128 && lower(x) == lower(y);
  }

  Set<int> now = close(<int>[0]);
  for (int i = 0; i < subject.length; i++) {
    final int ch = subject[i];
    final Set<int> next = <int>{};
    for (final int p in now) {
      if (p >= pattern.length) continue;
      final int c = pattern[p];
      if (c == percent) {
        next.add(p);
      } else if (c == underscore || same(c, ch)) {
        next.add(p + 1);
      }
    }
    now = close(next);
    if (now.isEmpty) return false;
  }
  return true;
}
