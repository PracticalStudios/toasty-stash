import '../../../data/models/admin/server_tasks.dart';

/// Builds the exact input object a task mutation sends (D105; the web UI's
/// `LibraryTasks.tsx` / `DataManagementTasks.tsx`).
///
/// * every switch of [kind] the server knows, with the user's value
///   ([switches]; the built-in default for a key missing there);
/// * Auto tag switches as `["*"]` (on) or `[]` (off);
/// * Generate adds [preview] as `previewOptions`;
/// * Clean always sends `dryRun` ([dryRun], required for Clean) and
///   `ignoreZipFileContents`;
/// * `paths` only for [ChosenFoldersScope], never for [WholeLibraryScope].
///
/// [serverKeys] are the input fields the server has (null: unknown, all
/// sent). Throws [StateError] when the scope needs `paths` and the server
/// has no such field (it would otherwise run on the whole library), or
/// when Clean has no [dryRun].
Map<String, Object> buildTaskInput(
  ServerTaskKind kind,
  TaskScope scope,
  Map<String, bool> switches, {
  PreviewSettings? preview,
  bool? dryRun,
  Set<String>? serverKeys,
}) {
  bool known(String key) => serverKeys == null || serverKeys.contains(key);
  final Map<String, Object> input = <String, Object>{};
  for (final TaskSwitchDef d in taskSwitchCatalog[kind]!) {
    if (kind == ServerTaskKind.clean && d.key == 'dryRun') continue;
    if (!known(d.key)) continue;
    final bool on = switches[d.key] ?? d.on;
    input[d.key] = kind == ServerTaskKind.autoTag
        ? (on ? const <String>['*'] : const <String>[])
        : on;
  }
  if (kind == ServerTaskKind.generate &&
      preview != null &&
      known('previewOptions')) {
    input['previewOptions'] = preview.toInput();
  }
  if (kind == ServerTaskKind.clean) {
    if (dryRun == null) throw StateError('Clean needs an explicit dryRun');
    input['dryRun'] = dryRun;
  }
  switch (scope) {
    case WholeLibraryScope():
      break;
    case ChosenFoldersScope(:final List<String> folders):
      if (!known('paths')) {
        throw StateError('${kind.inputType} has no paths on this server');
      }
      input['paths'] = List<String>.of(folders);
  }
  return input;
}

/// The switch values a task page opens with, in the web UI's read order:
/// `ui.taskDefaults.<key>`, else `configuration.defaults.<key>`, else the
/// built-in defaults. Within a saved object a missing key is off, as in
/// the web UI (it uses the saved object as a whole). Clean is never saved:
/// always the built-in values (both off).
Map<String, bool> resolveTaskSwitches(
  ServerTaskKind kind,
  TaskServerConfig config,
) {
  final String? key = kind.defaultsKey;
  final List<TaskSwitchDef> defs = taskSwitchCatalog[kind]!;
  if (key == null) return builtInSwitches(kind);
  final Object? all = config.ui['taskDefaults'];
  final Object? saved = all is Map ? all[key] : null;
  if (saved is Map) {
    return <String, bool>{
      for (final TaskSwitchDef d in defs)
        d.key: kind == ServerTaskKind.autoTag
            ? (saved[d.key] is List && (saved[d.key] as List).contains('*'))
            : saved[d.key] == true,
    };
  }
  final Map<String, bool>? old = config.configDefaults[kind];
  if (old != null) {
    return <String, bool>{
      for (final TaskSwitchDef d in defs) d.key: old[d.key] ?? false,
    };
  }
  return builtInSwitches(kind);
}

/// The object saved as `ui.taskDefaults.<key>` for [switches]: every switch
/// of [kind] the server knows ([serverKeys], null = all), Auto tag as
/// `["*"]` / `[]`. Folders and preview settings are never part of it.
/// Null for Clean (never saved).
Map<String, Object>? taskDefaultsPayload(
  ServerTaskKind kind,
  Map<String, bool> switches, {
  Set<String>? serverKeys,
}) {
  if (kind.defaultsKey == null) return null;
  return <String, Object>{
    for (final TaskSwitchDef d in taskSwitchCatalog[kind]!)
      if (serverKeys == null || serverKeys.contains(d.key))
        d.key: kind == ServerTaskKind.autoTag
            ? ((switches[d.key] ?? d.on)
                  ? const <String>['*']
                  : const <String>[])
            : (switches[d.key] ?? d.on),
  };
}
