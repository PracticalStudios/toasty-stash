/// Never show (D76.3, D77; `mockups/decisions/foryou-redesign.html`
/// "Never show"): the performers, studios and tags whose items never
/// appear in For you (Home, Reels, the Feed, Up next). Browse, search and
/// the entity pages still show them. Per server; kept by Reset all.
///
/// The list page groups them (× shows one again); its + opens a search
/// across performers, studios and tags (a filter row, Add / Added per
/// result). Both are full pages on phones and side panels on tablets.
///
/// Search cost: one list read per kind (≤ [NeverShowSearch.perKind] rows)
/// 300 ms after the last keystroke; older answers are dropped.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/server_session.dart';
import '../../../app/session/session_providers.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/result.dart';
import '../../../data/repos/entities/entity_repositories.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../feed/engine/feed_engine.dart';
import '../state/foryou_feedback.dart';

/// Opens the Never show list.
Future<void> showNeverShowPage(BuildContext context) {
  final AppLocalizations l = AppLocalizations.of(context);
  return showStashWindow<void>(
    context,
    kind: StashWindowKind.page,
    label: l.forYouNeverShow,
    builder: (BuildContext c) => StashWindowFrame(
      title: l.forYouNeverShow,
      trailing: StashIconButton(
        key: NeverShowPage.addKey,
        icon: Icons.add_rounded,
        semanticLabel: l.forYouNeverAddTitle,
        onPressed: () => showNeverShowSearch(c),
      ),
      body: const NeverShowPage(),
    ),
  );
}

/// Opens the search that adds to Never show.
Future<void> showNeverShowSearch(BuildContext context) {
  final AppLocalizations l = AppLocalizations.of(context);
  return showStashWindow<void>(
    context,
    kind: StashWindowKind.page,
    label: l.forYouNeverAddTitle,
    builder: (BuildContext c) => StashWindowFrame(
      title: l.forYouNeverAddTitle,
      body: const NeverShowSearch(),
    ),
  );
}

/// Initials of [name] (at most two letters).
String _initials(String name) => name
    .split(RegExp(r'\s+'))
    .where((String w) => w.isNotEmpty)
    .take(2)
    .map((String w) => w.characters.first.toUpperCase())
    .join();

/// A round (performer), rounded-square (studio) or "#" (tag) mark.
class _Mark extends StatelessWidget {
  const _Mark({required this.kind, required this.name, this.size = 24});

  final NeverShowKind kind;
  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool tag = kind == NeverShowKind.tag;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: tag ? p.fillStrong : scheme.primary.withValues(alpha: 0.35),
        shape: kind == NeverShowKind.performer
            ? BoxShape.circle
            : BoxShape.rectangle,
        borderRadius: kind == NeverShowKind.performer
            ? null
            : BorderRadius.circular(size / 4),
      ),
      child: Text(
        tag ? '#' : _initials(name),
        style: TextStyle(
          fontSize: size * 0.42,
          fontWeight: FontWeight.w700,
          color: p.textPrimary,
        ),
      ),
    );
  }
}

/// The list, grouped by kind.
class NeverShowPage extends ConsumerWidget {
  const NeverShowPage({super.key});

  static const Key addKey = ValueKey<String>('foryou-never-add');

  /// Key of the × of [id] of [kind].
  static Key removeKey(NeverShowKind kind, String id) =>
      ValueKey<String>('foryou-never-remove-${kind.name}-$id');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    final NeverShowList n = ref.watch(forYouFeedbackProvider).never;
    Widget group(NeverShowKind kind, String title) {
      final List<NamedRef> list = n.of(kind);
      return Padding(
        padding: const EdgeInsets.fromLTRB(
          StashTokens.space4,
          StashTokens.space4,
          StashTokens.space4,
          0,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      title,
                      style: t.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                Text('${list.length}', style: t.labelMedium),
              ],
            ),
            const SizedBox(height: StashTokens.space2),
            if (list.isEmpty)
              Text(
                l.forYouNeverNone,
                style: t.bodySmall?.copyWith(color: p.textMuted),
              )
            else
              Wrap(
                spacing: StashTokens.space2,
                runSpacing: StashTokens.space2,
                children: <Widget>[
                  for (final NamedRef r in list)
                    _NeverChip(
                      kind: kind,
                      entry: r,
                      onRemove: () {
                        ref.read(forYouFeedbackProvider.notifier).showAgain(
                          <(NeverShowKind, String)>[(kind, r.id)],
                        );
                        showStashToast(
                          context,
                          message: l.forYouNeverCanShow(r.name),
                        );
                      },
                    ),
                ],
              ),
          ],
        ),
      );
    }

    return ListView(
      key: const ValueKey<String>('foryou-never-page'),
      padding: const EdgeInsets.only(bottom: StashTokens.space5),
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(
            StashTokens.space4,
            StashTokens.space2,
            StashTokens.space4,
            0,
          ),
          child: Text(
            l.forYouNeverIntro,
            style: t.bodySmall?.copyWith(color: p.textMuted),
          ),
        ),
        group(NeverShowKind.performer, l.forYouNeverPerformers),
        group(NeverShowKind.studio, l.forYouNeverStudios),
        group(NeverShowKind.tag, l.forYouNeverTags),
      ],
    );
  }
}

class _NeverChip extends StatelessWidget {
  const _NeverChip({
    required this.kind,
    required this.entry,
    required this.onRemove,
  });

  final NeverShowKind kind;
  final NamedRef entry;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(4, 4, 0, 4),
      decoration: BoxDecoration(
        color: p.raised,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: p.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _Mark(kind: kind, name: entry.name),
          const SizedBox(width: StashTokens.space2),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 200),
            child: Text(
              entry.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          SizedBox(
            width: 36,
            height: 32,
            child: IconButton(
              key: NeverShowPage.removeKey(kind, entry.id),
              padding: EdgeInsets.zero,
              iconSize: 18,
              tooltip: l.forYouNeverRemove(entry.name),
              icon: Icon(Icons.close_rounded, color: p.textMuted),
              onPressed: onRemove,
            ),
          ),
        ],
      ),
    );
  }
}

/// One search answer.
typedef _Result = ({NeverShowKind kind, NamedRef ref, int scenes});

/// Search across performers, studios and tags; Add / Added per row.
class NeverShowSearch extends ConsumerStatefulWidget {
  const NeverShowSearch({super.key});

  /// Rows read per kind.
  static const int perKind = 10;

  static const Key fieldKey = ValueKey<String>('foryou-never-search');

  /// Key of a result's Add button.
  static Key addKey(NeverShowKind kind, String id) =>
      ValueKey<String>('foryou-never-add-${kind.name}-$id');

  @override
  ConsumerState<NeverShowSearch> createState() => _NeverShowSearchState();
}

class _NeverShowSearchState extends ConsumerState<NeverShowSearch> {
  final TextEditingController _q = TextEditingController();
  Timer? _debounce;
  int _asked = 0;
  NeverShowKind? _filter;
  List<_Result>? _results;
  bool _busy = false;

  @override
  void dispose() {
    _debounce?.cancel();
    _q.dispose();
    super.dispose();
  }

  void _changed(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), _search);
  }

  Future<void> _search() async {
    final String q = _q.text.trim();
    final int asked = ++_asked;
    if (q.isEmpty) {
      setState(() {
        _results = null;
        _busy = false;
      });
      return;
    }
    final ServerSession? s = ref.read(serverSessionProvider).value;
    if (s == null) return;
    setState(() => _busy = true);
    final EntityRepositories e = s.entities;
    Future<List<_Result>> read<C>(
      Future<Result<EntityPage<C>>> r,
      _Result Function(C) map,
    ) async {
      try {
        return <_Result>[
          for (final C c in (await r).valueOrNull?.items ?? <C>[]) map(c),
        ];
      } catch (_) {
        return const <_Result>[];
      }
    }

    const int n = NeverShowSearch.perKind;
    final List<List<_Result>> all = await Future.wait(<Future<List<_Result>>>[
      read<PerformerCard>(
        e.performers.list(
          q: q,
          perPage: n,
          withCount: false,
          sort: 'scenes_count',
          direction: 'DESC',
        ),
        (PerformerCard c) => (
          kind: NeverShowKind.performer,
          ref: NamedRef(c.id, c.name),
          scenes: c.sceneCount,
        ),
      ),
      read<StudioCard>(
        e.studios.list(
          q: q,
          perPage: n,
          withCount: false,
          sort: 'scenes_count',
          direction: 'DESC',
        ),
        (StudioCard c) => (
          kind: NeverShowKind.studio,
          ref: NamedRef(c.id, c.name),
          scenes: c.sceneCount,
        ),
      ),
      read<TagCard>(
        e.tags.list(
          q: q,
          perPage: n,
          withCount: false,
          sort: 'scenes_count',
          direction: 'DESC',
        ),
        (TagCard c) => (
          kind: NeverShowKind.tag,
          ref: NamedRef(c.id, c.name),
          scenes: c.sceneCount,
        ),
      ),
    ]);
    if (!mounted || asked != _asked) return;
    setState(() {
      _busy = false;
      _results = <_Result>[for (final List<_Result> r in all) ...r];
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    final NeverShowList never = ref.watch(forYouFeedbackProvider).never;
    final List<_Result> shown = <_Result>[
      for (final _Result r in _results ?? const <_Result>[])
        if (_filter == null || r.kind == _filter) r,
    ];
    String sub(_Result r) => switch (r.kind) {
      NeverShowKind.performer => l.forYouNeverPerformerResult(r.scenes),
      NeverShowKind.studio => l.forYouNeverStudioResult(r.scenes),
      NeverShowKind.tag => l.forYouNeverTagResult(r.scenes),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(
            StashTokens.space4,
            StashTokens.space1,
            StashTokens.space4,
            StashTokens.space2,
          ),
          child: TextField(
            key: NeverShowSearch.fieldKey,
            controller: _q,
            autofocus: true,
            onChanged: _changed,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => _search(),
            decoration: InputDecoration(
              hintText: l.forYouNeverSearchHint,
              prefixIcon: const Icon(Icons.search_rounded),
              isDense: true,
              filled: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(StashTokens.radiusMd),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: StashTokens.space4),
          child: Row(
            children: <Widget>[
              for (final (NeverShowKind? k, String label)
                  in <(NeverShowKind?, String)>[
                    (null, l.forYouNeverFilterAll),
                    (NeverShowKind.performer, l.forYouNeverPerformers),
                    (NeverShowKind.studio, l.forYouNeverStudios),
                    (NeverShowKind.tag, l.forYouNeverTags),
                  ])
                Padding(
                  padding: const EdgeInsetsDirectional.only(
                    end: StashTokens.space2,
                  ),
                  child: StashChip(
                    key: ValueKey<String>(
                      'foryou-never-filter-${k?.name ?? 'all'}',
                    ),
                    label: label,
                    selected: _filter == k,
                    onSelected: (_) => setState(() => _filter = k),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: StashTokens.space2),
        Expanded(
          child: _busy && _results == null
              ? Center(child: StashSpinner(semanticLabel: l.homeLoading))
              : shown.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(StashTokens.space5),
                  child: Text(
                    _results == null
                        ? l.forYouNeverSearchStart
                        : l.forYouNeverSearchEmpty,
                    textAlign: TextAlign.center,
                    style: t.bodyMedium?.copyWith(color: p.textMuted),
                  ),
                )
              : ListView(
                  children: <Widget>[
                    for (final _Result r in shown)
                      _row(context, l, r, sub(r), never),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _row(
    BuildContext context,
    AppLocalizations l,
    _Result r,
    String sub,
    NeverShowList never,
  ) {
    final bool added = never.contains(r.kind, r.ref.id);
    final ForYouFeedbackController ctl = ref.read(
      forYouFeedbackProvider.notifier,
    );
    return ListTile(
      leading: _Mark(kind: r.kind, name: r.ref.name, size: 38),
      title: Text(r.ref.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(sub),
      trailing: StashButton(
        key: NeverShowSearch.addKey(r.kind, r.ref.id),
        label: added ? l.forYouNeverAdded : l.forYouNeverAddButton,
        icon: added ? Icons.check_rounded : Icons.add_rounded,
        variant: added ? StashButtonVariant.text : StashButtonVariant.tonal,
        onPressed: () {
          if (added) {
            ctl.showAgain(<(NeverShowKind, String)>[(r.kind, r.ref.id)]);
            showStashToast(
              context,
              message: l.forYouNeverRemovedToast(r.ref.name),
            );
          } else {
            ctl.neverShow(<(NeverShowKind, NamedRef)>[(r.kind, r.ref)]);
            showStashToast(
              context,
              message: l.forYouNeverAddedToast(r.ref.name),
            );
          }
        },
      ),
    );
  }
}
