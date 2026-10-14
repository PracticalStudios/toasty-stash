import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/result.dart';
import '../../../data/models/admin/server_tasks.dart' show serverIsWindows;
import '../../../data/connection/server_setup_models.dart' show ServerDirectory;
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../data/folder_tree_cache.dart';
import '../domain/clean_findings.dart';
import '../state/folder_tree_providers.dart';
import '../state/task_providers.dart';
import '../state/task_runner.dart';
import 'task_parts.dart';
import 'task_window.dart';

/// "Choose folders" (D105.3, D107): browse the server's folders starting at
/// the library folders; open a folder to go deeper ("Up a directory" goes
/// back, never above a library folder), tap + to add the folder you are
/// in, remove chips with x. Done returns the chosen folders; Back leaves
/// them as they were. Folders only; what was chosen is not remembered
/// between tasks.
///
/// The server's listings are cached per server ([FolderTreeCache]): a
/// level opened before shows at once and is re-read in the background
/// (stale-while-revalidate); Refresh drops the cache and reads the open
/// folder again. The cache is for display only (D113.2): + stays off on a
/// cached level until the server's own fresh answer for it arrived.
///
/// D107: there is no typed or pasted path. A folder can only be added
/// when it was opened from the server's own listing and is a library
/// folder or inside one (the runner and the repository check this again).
class TaskFolderPicker extends ConsumerStatefulWidget {
  const TaskFolderPicker({
    super.key,
    required this.libraryFolders,
    this.initial = const <String>[],
  });

  final List<String> libraryFolders;
  final List<String> initial;

  @override
  ConsumerState<TaskFolderPicker> createState() => _TaskFolderPickerState();
}

class _TaskFolderPickerState extends ConsumerState<TaskFolderPicker> {
  late List<String> _chosen = List<String>.of(widget.initial);

  /// Folder open now; null = the library folders.
  String? _at;
  ServerDirectory? _dir;
  bool _loading = false;
  Failure? _failure;
  int _request = 0;

  /// The level on screen is the server's answer from this open, not only
  /// the cache's (r1 P1-3): + needs it.
  bool _verified = false;

  /// The cache this picker used last; released when the picker closes.
  FolderTreeCache? _used;

  FolderTreeCache get _cache {
    final FolderTreeCache cache = ref.read(folderTreeCacheProvider);
    // A new instance (server switch, sign-out): the old one is closed.
    if (!identical(cache, _used)) {
      _used?.release();
      cache.hold();
    }
    return _used = cache;
  }

  /// Inside the library: a library folder or a folder in one (D107).
  bool _inLibrary(String path) => isInsideLibrary(path, widget.libraryFolders);

  /// The server's kind, from its library folders (r5 P3-7).
  bool get _win => serverIsWindows(widget.libraryFolders);

  @override
  void initState() {
    super.initState();
    // The last tree of this server, so a level opens without the server;
    // then the whole tree in the background (D118.3).
    final FolderTreeCache cache = _cache;
    final TaskRunner? runner = ref.read(folderTreeCrawlProvider)
        ? ref.read(taskRunnerProvider)
        : null;
    unawaited(
      cache.hydrate(widget.libraryFolders).then((_) {
        if (!mounted || runner == null) return null;
        return cache.crawl(
          runner.directory,
          libraryRoots: widget.libraryFolders,
        );
      }),
    );
  }

  @override
  void dispose() {
    // Writes what changed and lets go of the levels until the next open.
    _used?.release();
    super.dispose();
  }

  void _home() {
    _request++;
    setState(() {
      _at = null;
      _dir = null;
      _loading = false;
      _failure = null;
      _verified = false;
    });
  }

  /// Opens [path], a library folder or an entry of a server listing. A
  /// level read before shows at once and is re-read in the background; an
  /// unread one waits for the server.
  Future<void> _open(String path) async {
    final TaskRunner? runner = ref.read(taskRunnerProvider);
    if (runner == null || !_inLibrary(path)) return _home();
    final FolderTreeCache cache = _cache;
    final ServerDirectory? cached = cache.lookup(
      path,
      libraryRoots: widget.libraryFolders,
    );
    final int request = ++_request;
    if (cached != null) {
      setState(() {
        _at = path;
        _dir = cached;
        _loading = false;
        _failure = null;
        _verified = false; // shown from the cache, not confirmed yet
      });
      unawaited(_revalidate(path, request, runner, cache));
      return;
    }
    setState(() {
      _loading = true;
      _failure = null;
      _verified = false;
    });
    final Result<ServerDirectory> r = await runner.directory(path);
    if (!mounted || request != _request) return;
    setState(() {
      _loading = false;
      _at = path;
      switch (r) {
        case Ok<ServerDirectory>(:final ServerDirectory value):
          _dir = value;
          _verified = true;
          cache.put(path, value, libraryRoots: widget.libraryFolders);
        case Err<ServerDirectory>(:final Failure failure):
          _failure = failure;
          _dir = null;
          _verified = false;
      }
    });
  }

  /// Re-reads [path] behind the cached level on screen; + turns on only
  /// when this answer arrives. A failed refresh keeps the cached level but
  /// says so, and + stays off.
  Future<void> _revalidate(
    String path,
    int request,
    TaskRunner runner,
    FolderTreeCache cache,
  ) async {
    // Refresh (or a library change) drops the cached levels first, while
    // this read is still out; its answer is older than the fresh one, so it
    // must not put itself back on top.
    final int generation = cache.generation;
    final Result<ServerDirectory> r = await runner.directory(path);
    if (!mounted) return;
    switch (r) {
      case Ok<ServerDirectory>(:final ServerDirectory value):
        if (cache.generation == generation) {
          cache.put(path, value, libraryRoots: widget.libraryFolders);
        }
        if (request != _request || _at != path) return;
        setState(() {
          _dir = value;
          _failure = null;
          _verified = true;
        });
      case Err<ServerDirectory>(:final Failure failure):
        if (request != _request || _at != path) return;
        setState(() {
          _failure = failure;
          _verified = false;
        });
    }
  }

  /// The manual Refresh: drops every cached level, then reads the open
  /// folder again (the library roots come from the task config).
  void _refresh() {
    _cache.invalidate();
    final String? at = _at;
    if (at != null) unawaited(_open(at));
  }

  /// One level up; from a library folder back to the library folders.
  void _up() {
    final String? at = _at;
    if (at == null) return;
    final String? parent = serverParentOf(at, windows: _win);
    final bool root = widget.libraryFolders.any(
      (String f) => sameServerPath(f, at, windows: _win),
    );
    if (root || parent == null || !_inLibrary(parent)) return _home();
    unawaited(_open(parent));
  }

  void _add() {
    final String? at = _at;
    if (at == null ||
        _dir == null ||
        _loading ||
        !_verified ||
        _failure != null ||
        !_inLibrary(at)) {
      return;
    }
    if (_chosen.any((String c) => sameServerPath(c, at, windows: _win))) {
      return;
    }
    setState(() => _chosen = <String>[..._chosen, at]);
  }

  void _remove(String f) => setState(
    () => _chosen = <String>[
      for (final String c in _chosen)
        if (c != f) c,
    ],
  );

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    // A server switch or a sign-out (credentials revision) builds a new
    // cache; drop what is on screen with it: never one session's tree for
    // another. The provider builds a fresh cache for either change, so a
    // new instance is the signal.
    ref.listen<FolderTreeCache>(folderTreeCacheProvider, (
      FolderTreeCache? before,
      FolderTreeCache next,
    ) {
      if (!identical(before, next)) _home();
    });
    final String? at = _at;
    // Only real children of the open folder (the server's listing of a
    // missing folder shows look-alike siblings instead).
    final List<String> list = at == null
        ? widget.libraryFolders
        : <String>[
            for (final String d in _dir?.directories ?? const <String>[])
              if (isStrictlyWithinServerPath(d, at, windows: _win)) d,
          ];
    final bool canAdd =
        at != null &&
        _dir != null &&
        !_loading &&
        _verified &&
        _failure == null &&
        _inLibrary(at);
    // Back discards the changes; Done returns them.
    return TaskPageFrame(
      title: l.tasksPickerTitle,
      action: StashIconButton(
        key: const ValueKey<String>('tasks-picker-refresh'),
        icon: Icons.refresh,
        semanticLabel: l.adminRefresh,
        onPressed: _refresh,
      ),
      body: ListView(
        key: const ValueKey<String>('tasks-picker'),
        padding: const EdgeInsets.only(bottom: StashTokens.space5),
        children: <Widget>[
          TaskSectionLabel(l.tasksPickerChosen),
          TaskCard(
            children: <Widget>[
              if (_chosen.isEmpty)
                TaskRow(
                  title: l.tasksPickerNothing,
                  subtitle: l.tasksPickerNothingDetail,
                )
              else
                TaskChips(paths: _chosen, onRemove: _remove, indent: false),
            ],
          ),
          TaskSectionLabel(
            at == null ? l.tasksPickerLibrary : l.tasksPickerBrowse,
          ),
          TaskCard(
            children: <Widget>[
              if (at != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
                  child: Row(
                    children: <Widget>[
                      // The open folder, read only (D107: no typed paths).
                      Expanded(
                        child: Text(
                          at,
                          key: const ValueKey<String>('tasks-picker-at'),
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                      const SizedBox(width: StashTokens.space2),
                      IconButton.filled(
                        key: const ValueKey<String>('tasks-picker-add'),
                        tooltip: l.tasksPickerAddSemantic,
                        onPressed: canAdd ? _add : null,
                        icon: const Icon(Icons.add),
                      ),
                    ],
                  ),
                ),
              if (_loading) const LinearProgressIndicator(minHeight: 2),
              if (at != null)
                TaskRow(
                  key: const ValueKey<String>('tasks-picker-up'),
                  title: l.tasksPickerUp,
                  leading: Icon(Icons.arrow_upward, color: p.textMuted),
                  onTap: _loading ? null : _up,
                ),
              if (_failure != null) TaskRow(title: l.tasksPickerFailed),
              if (at != null && _failure == null && !_loading && list.isEmpty)
                TaskRow(title: l.tasksPickerEmpty),
              for (final String f in list)
                TaskRow(
                  key: ValueKey<String>('tasks-picker-folder:$f'),
                  title: at == null ? f : _name(f),
                  subtitle: at == null ? l.tasksPickerLibraryFolder : null,
                  leading: Icon(Icons.folder, color: p.star),
                  trailing: Icon(Icons.chevron_right, color: p.textMuted),
                  onTap: _loading ? null : () => _open(f),
                ),
            ],
          ),
        ],
      ),
      bottom: StashButton(
        key: const ValueKey<String>('tasks-picker-done'),
        label: _chosen.isEmpty
            ? l.tasksPickerDone
            : l.tasksPickerDoneCount(_chosen.length),
        icon: Icons.check,
        variant: StashButtonVariant.filled,
        expand: true,
        onPressed: () => Navigator.of(context).pop(_chosen),
      ),
    );
  }

  static String _name(String full) {
    final List<String> parts = full
        .split(RegExp(r'[\\/]'))
        .where((String s) => s.isNotEmpty)
        .toList();
    return parts.isEmpty ? full : parts.last;
  }
}
