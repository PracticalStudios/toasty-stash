part of 'task_runner.dart';

// The server reads behind the task guards (D105 r4-r6): the look-alike reach
// checks (B1, P1-A, P1-B, P2-A), the queue rule, the tracked-file counts and
// the folder presence probe (P1-1, P2-C, r6 P2-1).
// A part of task_runner.dart so they stay private to the runner's library.

extension _TaskGuards on TaskRunner {
  /// D105 r4 B1: for a chosen-folders [scope], whether Stash's path filter
  /// for [kind] also reaches items outside the chosen folders. Null = it
  /// does not (or the whole library was chosen); otherwise a refusal:
  /// [TaskRefusal.widerThanChosen] naming the folders, or
  /// [TaskRefusal.reachUnknown] when a count could not be read. Auto tag
  /// counts scenes, images and galleries, Generate scenes and images; each
  /// kind is compared on its own (r5 P3-1).
  ///
  /// r5 P1-A: Stash's Auto tag filter (`task_autotag.go:425-498`) is
  /// `(path1 AND organized = false) OR path2 OR …`: only the FIRST chosen
  /// folder skips organized items. The counts mirror that exactly, in the
  /// order the scope sends the folders (the repository keeps it).
  ///
  /// Cost: one request of six counts per chosen folder.
  Future<TaskRefused?> _wider(
    ServerTaskKind kind,
    TaskScope scope,
    List<String> libraryFolders,
  ) async {
    if (scope is! ChosenFoldersScope) return null;
    final bool windows = TaskRunner.windowsFor(libraryFolders);
    final List<String> wider = <String>[];
    for (int i = 0; i < scope.folders.length; i++) {
      final String f = scope.folders[i];
      final Result<MediaReach> r = await send<MediaReach>(
        () => tasks.reachMedia(
          f,
          windows: windows,
          unorganizedOnly: kind == ServerTaskKind.autoTag && i == 0,
        ),
      );
      switch (r) {
        case Err<MediaReach>():
          return const TaskRefused(TaskRefusal.reachUnknown);
        case Ok<MediaReach>(:final MediaReach value):
          final bool outside = kind == ServerTaskKind.autoTag
              ? value.reachesOutside
              : value.reachesOutsideScenesImages;
          if (outside) wider.add(f);
      }
    }
    return wider.isEmpty
        ? null
        : TaskRefused(TaskRefusal.widerThanChosen, folders: wider);
  }

  /// D105 r5 P2-A / r6 P3-2: no folder that Stash's path filter for a
  /// chosen folder could reach may exist next to the path, tracked or not
  /// ([likePrefixCouldMatch]: `_` = any one character, `%` = any run, ASCII
  /// case ignored):
  /// * at every level from the chosen folder up to its library folder, the
  ///   parent's listing must hold no look-alike of that level (a wildcard
  ///   or case twin in a higher folder name, `D:\my_media\clips` against
  ///   `D:\myXmedia\clips`, is seen here);
  /// * no other library folder (a share root has no listable parent, so
  ///   library folders are compared by name) may be reachable.
  /// Folders outside every library folder hold nothing Stash tracks and
  /// are not listed. Null = go ahead; a listing that fails refuses
  /// ([TaskRefusal.reachUnknown]).
  ///
  /// Cost: one `directory` read per level between the chosen folder and
  /// its library folder (usually 1-5) per chosen folder.
  Future<TaskRefused?> _lookAlikeSiblings(
    TaskScope scope,
    List<String> libraryFolders,
  ) async {
    if (scope is! ChosenFoldersScope) return null;
    final bool windows = TaskRunner.windowsFor(libraryFolders);
    final String sep = windows ? r'\' : '/';
    String dirOf(String p) {
      final String n = p.endsWith(sep) ? p : '$p$sep';
      return n;
    }

    final List<String> wider = <String>[];
    for (final String f in scope.folders) {
      final String pattern = ServerTasksRepository.stashPathLike(
        f,
        windows: windows,
      );
      // r7 P3-1: another library folder that is neither around nor inside
      // the chosen folder is compared by name.
      bool lookAlike = libraryFolders.any(
        (String r) =>
            !isWithinServerPath(f, r, windows: windows) &&
            !isWithinServerPath(r, f, windows: windows) &&
            likePrefixCouldMatch(pattern, dirOf(r)),
      );
      // r7 P3-1: the OUTERMOST library folder that holds the chosen folder
      // (nested library folders), so every level below it is listed.
      String? root;
      for (final String r in libraryFolders) {
        if (!isWithinServerPath(f, r, windows: windows)) continue;
        if (root == null ||
            isStrictlyWithinServerPath(root, r, windows: windows)) {
          root = r;
        }
      }
      String level = f;
      while (!lookAlike &&
          root != null &&
          isStrictlyWithinServerPath(level, root, windows: windows)) {
        final String? parent = serverParentOf(level, windows: windows);
        if (parent == null) break;
        final Result<ServerDirectory> up = await send<ServerDirectory>(
          () => tasks.directory(parent),
        );
        if (up is! Ok<ServerDirectory>) {
          return const TaskRefused(TaskRefusal.reachUnknown);
        }
        final String at = level;
        lookAlike = up.value.directories.any(
          (String d) =>
              !sameServerPath(d, at, windows: windows) &&
              likePrefixCouldMatch(pattern, dirOf(d)),
        );
        level = parent;
      }
      if (lookAlike) wider.add(f);
    }
    return wider.isEmpty
        ? null
        : TaskRefused(TaskRefusal.widerThanChosen, folders: wider);
  }

  /// D105 r5 P2-A: Auto tag on chosen folders runs when it reaches the
  /// front of the queue; a job ahead of it (a whole-library scan started
  /// elsewhere) could first add items to a look-alike folder. So the queue
  /// must be empty. r6 P3-1: read last, right before the send (after the
  /// counts), so a job queued during the counts is seen. The scan this app
  /// pairs with an Auto tag is queued after this check.
  Future<TaskRefused?> _queueEmpty(TaskScope scope) async {
    if (scope is! ChosenFoldersScope) return null;
    final Result<List<ServerJob>> queue = await send<List<ServerJob>>(
      admin.jobQueue,
    );
    switch (queue) {
      case Err<List<ServerJob>>():
        return const TaskRefused(TaskRefusal.queueUnknown);
      case Ok<List<ServerJob>>(:final List<ServerJob> value):
        return value.any((ServerJob j) => j.status.isActive)
            ? const TaskRefused(TaskRefusal.queueBusy)
            : null;
    }
  }

  /// Everything Auto tag on chosen folders checks around its confirm, the
  /// queue last (r6 P3-1).
  Future<TaskRefused?> _autoTagGuards(
    TaskScope scope,
    List<String> libraryFolders,
  ) async =>
      await _lookAlikeSiblings(scope, libraryFolders) ??
      await _wider(ServerTaskKind.autoTag, scope, libraryFolders) ??
      await _queueEmpty(scope);

  /// D105 r5 P1-B: for a chosen-folders Clean, whether Stash's Clean filter
  /// also reaches files in folders that were not chosen (`like` > exact),
  /// before and after the confirm. Null = it does not; a count that fails
  /// refuses ([TaskRefusal.reachUnknown]).
  Future<TaskRefused?> _cleanWider(
    TaskScope scope,
    List<String> libraryFolders,
  ) async {
    if (scope is! ChosenFoldersScope) return null;
    final bool windows = TaskRunner.windowsFor(libraryFolders);
    final List<String> wider = <String>[];
    for (final String f in scope.folders) {
      final Result<FileReach> r = await send<FileReach>(
        () => tasks.reachFiles(f, windows: windows, withFolders: countsFolders),
      );
      if (r is! Ok<FileReach>) {
        return const TaskRefused(TaskRefusal.reachUnknown);
      }
      if (fileReachWider(r.value)) wider.add(f);
    }
    return wider.isEmpty
        ? null
        : TaskRefused(TaskRefusal.widerThanChosen, folders: wider);
  }

  /// Runs [read] over [items], at most [probeConcurrency] at once, in
  /// order; stops early (null) at the first null answer.
  Future<List<R>?> _each<T, R>(
    List<T> items,
    Future<R?> Function(T item) read,
  ) async {
    final List<R?> out = List<R?>.filled(items.length, null);
    bool failed = false;
    int next = 0;
    Future<void> worker() async {
      while (!failed && next < items.length) {
        final int i = next++;
        final R? v = await read(items[i]);
        if (v == null) {
          failed = true;
          return;
        }
        out[i] = v;
      }
    }

    await Future.wait(<Future<void>>[
      for (int w = 0; w < probeConcurrency.clamp(1, 16); w++) worker(),
    ]);
    return failed ? null : out.cast<R>();
  }

  bool _hasMutation(String name, {String? arg}) {
    final SchemaSnapshot? s = schema;
    if (s == null || s.fieldsOf(s.mutationType).isEmpty) return true;
    return s.hasRootField(s.mutationType, name, arg: arg);
  }

  /// Folders that look like a disconnected drive (-> entries inside) for
  /// a check with [entries] on [scopeFolders]; null when it cannot be told
  /// (a count the server did not give, or more than [maxProbes] folders).
  /// See [disconnectedFolders].
  ///
  /// Cost (D105 r4 P3-6): one count per target, [probeConcurrency] at once;
  /// each count is one pass over the files table (~0.1-0.3 s at 100k files),
  /// so 300 targets take roughly 10-25 s per pass instead of 30-90 s.
  Future<Map<String, int>?> _disconnected(
    List<String> scopeFolders,
    List<CleanEntry> entries, {
    required bool windows,
  }) async {
    final List<String> targets = countTargets(
      scopeFolders,
      entries,
      windows: windows,
    );
    if (targets.length > maxProbes) return null;
    final List<int>? read = await _each<String, int>(targets, (String t) async {
      final Result<int> r = await send<int>(
        () => tasks.countFiles(t, windows: windows),
      );
      return r is Ok<int> ? r.value : null;
    });
    if (read == null) return null;
    return disconnectedFolders(
      scopeFolders: scopeFolders,
      entries: entries,
      fileCounts: <String, int?>{
        for (int i = 0; i < targets.length; i++) targets[i]: read[i],
      },
      windows: windows,
    );
  }

  /// D105 r4 P1-1: how each of [folders] looks on the server now: whether
  /// its parent's listing names it (a missing folder answers `directory`
  /// like an empty one, so only the parent can tell) and its sub-folders
  /// (null when its own listing failed, as for a missing drive). Parent
  /// listings are read once per pass; [probeConcurrency] reads at once.
  /// A failed read is a state, not an error: compared later.
  ///
  /// Cost: at most two `directory` reads per folder (one `ReadDir` each on
  /// the server, milliseconds); memory O(sub-folders).
  Future<Map<String, FolderPresence>> _presence(
    List<String> folders, {
    required bool windows,
    Map<String, Future<Result<ServerDirectory>>>? cache,
  }) async {
    final Map<String, Future<Result<ServerDirectory>>> listings =
        cache ?? <String, Future<Result<ServerDirectory>>>{};
    Future<Result<ServerDirectory>> list(String f) => listings.putIfAbsent(
      normalizeServerPath(f, windows: windows),
      () => send<ServerDirectory>(() => tasks.directory(f)),
    );
    final List<FolderPresence>? read = await _each<String, FolderPresence>(
      folders,
      (String f) async {
        final Result<ServerDirectory> own = await list(f);
        final String? parent = serverParentOf(f, windows: windows);
        bool listed = true;
        if (parent != null) {
          final Result<ServerDirectory> up = await list(parent);
          listed =
              up is Ok<ServerDirectory> &&
              up.value.directories.any(
                (String d) => sameServerPath(d, f, windows: windows),
              );
        }
        return FolderPresence(
          listed: listed,
          children: own is Ok<ServerDirectory>
              ? List<String>.unmodifiable(<String>[
                  for (final String d in own.value.directories)
                    if (isStrictlyWithinServerPath(d, f, windows: windows)) d,
                ])
              : null,
        );
      },
    );
    return <String, FolderPresence>{
      for (int i = 0; i < folders.length; i++) folders[i]: read![i],
    };
  }

  /// The presence probe of a finished check: every count target, then the
  /// folders below EVERY probed folder breadth-first (r6 P2-1: also below a
  /// folder that holds a marked file; drives or shares mounted at any depth
  /// inside a library folder, r5 P2-C), until [maxProbes] folders were
  /// probed. A folder is probed once and walked once ("probed" and
  /// "walked" are kept apart, so a count target met again in the walk has
  /// its sub-folders followed without a second probe). `truncated` = the
  /// budget ran out with folders left unprobed (the check says so).
  ///
  /// Cost: at most [maxProbes] folders, two `directory` reads each at most
  /// (parents are read once per pass).
  Future<({Map<String, FolderPresence> presence, bool truncated})>
  _checkPresence(
    List<String> scopeFolders,
    List<CleanEntry> entries, {
    required bool windows,
  }) async {
    final Map<String, Future<Result<ServerDirectory>>> cache =
        <String, Future<Result<ServerDirectory>>>{};
    String key(String p) => normalizeServerPath(p, windows: windows);
    final List<String> targets = countTargets(
      scopeFolders,
      entries,
      windows: windows,
    );
    final Map<String, FolderPresence> out = await _presence(
      targets,
      windows: windows,
      cache: cache,
    );
    final Map<String, String> probed = <String, String>{
      for (final String t in targets) key(t): t,
    };
    final Set<String> walked = <String>{};
    final Set<String> queued = <String>{};
    List<String> frontier = List<String>.of(targets);
    int budget = maxProbes - targets.length;
    while (frontier.isNotEmpty) {
      final List<String> toProbe = <String>[];
      final List<String> known = <String>[];
      for (final String f in frontier) {
        if (!walked.add(key(f))) continue;
        final FolderPresence? p = out[probed[key(f)] ?? f];
        for (final String c in p?.children ?? const <String>[]) {
          final String k = key(c);
          if (probed.containsKey(k)) {
            if (!walked.contains(k)) known.add(probed[k]!);
          } else if (queued.add(k)) {
            toProbe.add(c);
          }
        }
      }
      if (toProbe.isNotEmpty) {
        if (budget <= 0) return (presence: out, truncated: true);
        final List<String> batch = toProbe.take(budget).toList();
        out.addAll(await _presence(batch, windows: windows, cache: cache));
        for (final String b in batch) {
          probed[key(b)] = b;
        }
        budget -= batch.length;
        if (batch.length < toProbe.length) {
          return (presence: out, truncated: true);
        }
        frontier = <String>[...known, ...batch];
      } else {
        frontier = known;
      }
    }
    return (presence: out, truncated: false);
  }
}
