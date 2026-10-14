/// The duplicate scene finder (D5; Stash web UI Settings > Tools >
/// "Duplicate Scenes", `SceneDuplicateChecker`). No entry point since D125
/// removed Settings > Tools (owner asked to keep or relocate: pending).
///
/// The page asks the server for groups of scenes whose perceptual hashes
/// are close (search accuracy Exact / High / Medium / Low) and whose
/// durations differ by at most the chosen time, largest groups first. A
/// scene is ticked by a tap; the "Select" menu ticks every scene of each
/// group except the one to keep (largest file, highest resolution,
/// oldest or newest file), optionally only in groups whose codecs match.
/// Ticked scenes can be edited together or deleted (the regular bulk
/// editor and bulk delete, which asks first). Each scene's "⋮" plays it,
/// merges it with the rest of its group (the regular merge page, this
/// scene kept) or deletes it (the regular delete confirmation). After a
/// delete or merge the search runs again.
///
/// A note says how many scenes have no perceptual hash yet (the finder
/// can't see them; generating them is a server task, D3).
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/router/push_transition.dart';
import '../../../app/router/nav_intents.dart';
import '../../../app/router/routes.dart';
import '../../../app/session/image_providers.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/result.dart';
import '../../../data/media/session_images.dart' show SessionImageLoader;
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../browse/ui/browse_strings.dart';
import '../../connection/auth_recovery.dart';
import '../data/tools_source.dart';
import '../domain/duplicate_select.dart';
import '../state/bulk_runner.dart' show BulkOutcome;
import 'bulk_edit.dart';
import 'delete_confirm.dart';
import 'edit_strings.dart';
import 'merge_screen.dart' show MergeOutcome, mergeItems;

part 'duplicate_finder_parts.dart';

/// Opens the duplicate finder above the whole shell.
Future<void> openDuplicateFinder(BuildContext context) =>
    Navigator.of(context, rootNavigator: true).push<void>(
      StashPushRoute<void>(
        context: context,
        fullscreenDialog: true,
        builder: (BuildContext _) => const DuplicateFinderScreen(),
      ),
    );

/// The finder page (see the library comment).
class DuplicateFinderScreen extends ConsumerStatefulWidget {
  const DuplicateFinderScreen({super.key});

  @override
  ConsumerState<DuplicateFinderScreen> createState() =>
      _DuplicateFinderScreenState();
}

class _DuplicateFinderScreenState extends ConsumerState<DuplicateFinderScreen> {
  DuplicateAccuracy _accuracy = DuplicateAccuracy.exact;
  DuplicateDuration _duration = DuplicateDuration.one;
  bool _onlyMatchingCodecs = true;

  bool _loading = true;
  Failure? _failure;
  List<List<DuplicateScene>> _groups = const <List<DuplicateScene>>[];
  int _missingPhash = 0;
  final Set<String> _ticked = <String>{};
  int _request = 0;

  @override
  void initState() {
    super.initState();
    unawaited(_search());
    unawaited(_loadMissing());
  }

  ToolsSource? get _src => ref.read(toolsSourceProvider);

  Future<void> _search() async {
    final ToolsSource? src = _src;
    if (src == null) return;
    final int id = ++_request;
    setState(() {
      _loading = true;
      _failure = null;
    });
    final Result<List<List<DuplicateScene>>> r = await src.duplicates(
      distance: _accuracy.distance,
      durationDiff: _duration.seconds,
    );
    if (!mounted || id != _request) return;
    switch (r) {
      case Ok<List<List<DuplicateScene>>>(:final value):
        final Set<String> present = <String>{
          for (final List<DuplicateScene> g in value)
            for (final DuplicateScene s in g) s.id,
        };
        setState(() {
          _loading = false;
          _groups = sortDuplicateGroups(value);
          _ticked.retainAll(present);
        });
      case Err<List<List<DuplicateScene>>>(:final Failure failure):
        ref.read(authRecoveryProvider.notifier).report(failure);
        setState(() {
          _loading = false;
          _failure = failure;
        });
    }
  }

  Future<void> _loadMissing() async {
    final Result<int>? r = await _src?.missingPhashCount();
    if (!mounted || r == null) return;
    setState(() => _missingPhash = r.valueOrNull ?? 0);
  }

  void _setAccuracy(DuplicateAccuracy a) {
    if (a == _accuracy) return;
    setState(() {
      _accuracy = a;
      _ticked.clear();
    });
    unawaited(_search());
  }

  void _setDuration(DuplicateDuration d) {
    if (d == _duration) return;
    setState(() {
      _duration = d;
      _ticked.clear();
    });
    unawaited(_search());
  }

  void _toggle(String id) => setState(() {
    if (!_ticked.remove(id)) _ticked.add(id);
  });

  void _pick(DuplicatePick? pick) => setState(() {
    _ticked.clear();
    if (pick == null) return;
    _ticked.addAll(
      duplicatePickIds(_groups, pick, onlyMatchingCodecs: _onlyMatchingCodecs),
    );
  });

  void _setOnlyMatchingCodecs(bool v) => setState(() {
    _onlyMatchingCodecs = v;
    _ticked.clear();
  });

  List<String> get _tickedIds => <String>[
    for (final List<DuplicateScene> g in _groups)
      for (final DuplicateScene s in g)
        if (_ticked.contains(s.id)) s.id,
  ];

  Future<void> _editTicked() async {
    final List<String> ids = _tickedIds;
    if (ids.isEmpty) return;
    final BulkEditResult? r = await openBulkEditor(
      context,
      kind: EditEntity.scene,
      ids: ids,
    );
    if (!mounted || r == null || r.outcome.done.isEmpty) return;
    setState(_ticked.clear);
  }

  Future<void> _deleteTicked() async {
    final List<String> ids = _tickedIds;
    if (ids.isEmpty) return;
    final BulkOutcome? o = await confirmBulkDelete(
      context,
      kind: EditEntity.scene,
      ids: ids,
    );
    if (!mounted || o == null || o.done.isEmpty) return;
    setState(() => _ticked.removeAll(o.done));
    await _search();
  }

  Future<void> _deleteOne(DuplicateScene s) async {
    final bool deleted = await confirmAndDelete(
      context,
      kind: EditEntity.scene,
      id: s.id,
    );
    if (!deleted || !mounted) return;
    setState(() => _ticked.remove(s.id));
    await _search();
  }

  Future<void> _mergeFrom(List<DuplicateScene> group, DuplicateScene s) async {
    final MergeOutcome? o = await mergeItems(
      context,
      kind: EditEntity.scene,
      ids: duplicateMergeIds(group, s, _ticked),
      destinationId: s.id,
    );
    if (!mounted || o == null || o.merged.isEmpty) return;
    setState(() => _ticked.removeAll(o.merged));
    await _search();
  }

  void _play(DuplicateScene s) =>
      ref.read(navIntentsProvider).push(AppRoutes.playerScene(s.id));

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final int ticked = _ticked.length;
    return Scaffold(
      key: const ValueKey<String>('dupes-screen'),
      appBar: AppBar(
        leading: IconButton(
          key: const ValueKey<String>('dupes-close'),
          tooltip: l.editClose,
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(l.dupesTitle, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: <Widget>[
          _SelectMenu(
            enabled: !_loading && _groups.isNotEmpty,
            onlyMatchingCodecs: _onlyMatchingCodecs,
            onPick: _pick,
            onOnlyMatchingCodecs: _setOnlyMatchingCodecs,
          ),
          const SizedBox(width: StashTokens.space1),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: <Widget>[
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 960),
                  child: _body(l),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: ticked == 0
          ? null
          : _TickedBar(
              count: ticked,
              enabled: true,
              onEdit: () => unawaited(_editTicked()),
              onDelete: () => unawaited(_deleteTicked()),
            ),
    );
  }

  Widget _body(AppLocalizations l) {
    final List<Widget> head = <Widget>[
      _Options(
        accuracy: _accuracy,
        duration: _duration,
        enabled: !_loading,
        onAccuracy: _setAccuracy,
        onDuration: _setDuration,
      ),
      if (_missingPhash > 0)
        _Note(
          key: const ValueKey<String>('dupes-missing-phash'),
          text: l.dupesMissingPhash(
            _missingPhash,
            EditStrings.number(l, _missingPhash),
          ),
          icon: Icons.warning_amber_rounded,
        ),
    ];
    if (_loading) {
      return ListView(
        key: const ValueKey<String>('dupes-list'),
        children: <Widget>[
          ...head,
          Padding(
            padding: const EdgeInsets.all(StashTokens.space6),
            child: Column(
              key: const ValueKey<String>('dupes-loading'),
              children: <Widget>[
                StashSpinner(semanticLabel: l.dupesSearching),
                const SizedBox(height: StashTokens.space3),
                Text(
                  _accuracy == DuplicateAccuracy.exact
                      ? l.dupesSearching
                      : l.dupesSearchingSlow,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      );
    }
    final Failure? f = _failure;
    if (f != null) {
      return ListView(
        key: const ValueKey<String>('dupes-list'),
        children: <Widget>[
          ...head,
          StateBlock(
            key: const ValueKey<String>('dupes-error'),
            kind: StateBlockKind.error,
            title: l.dupesFailed,
            message: EditStrings.failureMessage(l, f),
            actionLabel: l.browseRetry,
            onAction: () => unawaited(_search()),
          ),
        ],
      );
    }
    final SessionImageLoader? images = ref.watch(sessionImageLoaderProvider);
    // Rows: head, the count line, then per group its header and scenes.
    final List<(int, int)> rows = <(int, int)>[
      for (int g = 0; g < _groups.length; g++) ...<(int, int)>[
        (g, -1),
        for (int s = 0; s < _groups[g].length; s++) (g, s),
      ],
    ];
    return ListView.builder(
      key: const ValueKey<String>('dupes-list'),
      padding: const EdgeInsets.only(bottom: StashTokens.space5),
      itemCount: head.length + 1 + rows.length,
      itemBuilder: (BuildContext c, int i) {
        if (i < head.length) return head[i];
        if (i == head.length) {
          return _Note(
            key: const ValueKey<String>('dupes-count'),
            text: _groups.isEmpty
                ? l.dupesNone
                : l.dupesFound(
                    _groups.length,
                    EditStrings.number(l, _groups.length),
                  ),
            header: true,
          );
        }
        final (int g, int s) = rows[i - head.length - 1];
        final List<DuplicateScene> group = _groups[g];
        if (s < 0) {
          return _GroupHeader(
            key: ValueKey<String>('dupes-group-$g'),
            index: g,
            count: group.length,
            codecsDiffer: !codecsMatch(group),
          );
        }
        final DuplicateScene scene = group[s];
        return _SceneRow(
          key: ValueKey<String>('dupes-scene-${scene.id}'),
          scene: scene,
          ticked: _ticked.contains(scene.id),
          image: images?.provider(scene.screenshotUrl),
          writable: true,
          onTap: () => _toggle(scene.id),
          onPlay: () => _play(scene),
          onMerge: group.length < 2
              ? null
              : () => unawaited(_mergeFrom(group, scene)),
          onDelete: () => unawaited(_deleteOne(scene)),
        );
      },
    );
  }
}
