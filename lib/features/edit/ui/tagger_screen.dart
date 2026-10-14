/// The stash-box taggers (Stash web UI "Tagger" view of scenes, D8, and
/// of tags, D17). Entry: a Browse selection of scenes or tags, "⋮" >
/// "Tag with stash-box".
///
/// The page lists the chosen items with, for the chosen stash-box, their
/// state: already tagged (its stash ID), or not yet. Scenes: "Find
/// matches" asks the stash-box for every untagged scene by fingerprints
/// (`scrapeMultiScenes`, 20 scenes a request) and shows how many
/// candidates each has; a tap opens the scene's editor with the scrape
/// page on that stash-box's match (the candidates found are reused), so
/// the usual compare picks what to take and Save writes it, stash ID
/// included. Tags: a tap opens the tag match page (search by name or
/// stash ID, pick, compare, save). Rows update when their item is saved.
///
/// The stash-box batch jobs of the web UI ("Batch Add", "Batch Update",
/// Identify) are server tasks and stay out (D3).
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/router/push_transition.dart';
import '../../../app/session/image_providers.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/offline/connectivity.dart';
import '../../../core/result.dart';
import '../../../data/media/session_images.dart' show SessionImageLoader;
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../connection/auth_recovery.dart';
import '../data/tagger_source.dart';
import '../domain/tag_match.dart';
import '../state/edit_events.dart';
import '../state/editor_controller.dart' show EditTarget;
import 'edit_strings.dart';
import 'entity_editor_screen.dart';
import 'scrape_screen.dart' show ScrapeLaunch;
import 'tag_match_screen.dart';

/// Scenes asked of the stash-box per fingerprint request.
const int taggerMatchChunk = 20;

/// Opens the tagger for [ids] of [kind] (scenes or tags; at most
/// [TaggerRepository.maxItems], the rest are left out).
Future<void> openTagger(
  BuildContext context, {
  required EditEntity kind,
  required List<String> ids,
}) => Navigator.of(context, rootNavigator: true).push<void>(
  StashPushRoute<void>(
    context: context,
    fullscreenDialog: true,
    builder: (BuildContext _) => TaggerScreen(
      kind: kind,
      ids: ids.take(TaggerRepository.maxItems).toList(),
    ),
  ),
);

/// The tagger page (see the library comment).
class TaggerScreen extends ConsumerStatefulWidget {
  const TaggerScreen({super.key, required this.kind, required this.ids});

  final EditEntity kind;
  final List<String> ids;

  @override
  ConsumerState<TaggerScreen> createState() => _TaggerScreenState();
}

class _TaggerScreenState extends ConsumerState<TaggerScreen> {
  List<StashBoxInfo> _boxes = const <StashBoxInfo>[];
  String? _endpoint;
  List<TaggerItem> _items = const <TaggerItem>[];
  bool _loading = true;
  Failure? _failure;

  /// Scene id → candidates found on [_endpoint] (absent: not asked).
  final Map<String, List<Map<String, Object?>>> _matches =
      <String, List<Map<String, Object?>>>{};
  bool _matching = false;
  int _request = 0;

  bool get _scenes => widget.kind == EditEntity.scene;

  TaggerSource? get _src => ref.read(taggerSourceProvider);

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final TaggerSource? src = _src;
    if (src == null) return;
    final int id = ++_request;
    setState(() {
      _loading = true;
      _failure = null;
    });
    final Future<Result<List<StashBoxInfo>>> boxes = src.stashBoxes();
    final Result<List<TaggerItem>> items = await src.items(
      widget.kind,
      widget.ids,
    );
    final Result<List<StashBoxInfo>> b = await boxes;
    if (!mounted || id != _request) return;
    final Failure? f = items.failureOrNull ?? b.failureOrNull;
    if (f != null) ref.read(authRecoveryProvider.notifier).report(f);
    setState(() {
      _loading = false;
      _failure = f;
      _items = items.valueOrNull ?? const <TaggerItem>[];
      _boxes = b.valueOrNull ?? const <StashBoxInfo>[];
      if (!_boxes.any((StashBoxInfo x) => x.endpoint == _endpoint)) {
        _endpoint = _boxes.firstOrNull?.endpoint;
      }
    });
  }

  /// Reads [id] again after it was saved (its stash IDs changed).
  Future<void> _reload(String id) async {
    final Result<List<TaggerItem>>? r = await _src?.items(widget.kind, <String>[
      id,
    ]);
    final TaggerItem? fresh = r?.valueOrNull?.firstOrNull;
    if (!mounted || fresh == null) return;
    setState(() {
      _items = <TaggerItem>[
        for (final TaggerItem i in _items) i.id == id ? fresh : i,
      ];
    });
  }

  void _setEndpoint(String endpoint) {
    if (endpoint == _endpoint) return;
    setState(() {
      _endpoint = endpoint;
      _matches.clear();
    });
  }

  /// Asks the stash-box for every untagged scene, [taggerMatchChunk] at
  /// a time; a failed chunk is said once and its scenes stay unasked.
  Future<void> _findMatches() async {
    final TaggerSource? src = _src;
    final String? endpoint = _endpoint;
    if (src == null || endpoint == null || _matching) return;
    final List<String> ids = <String>[
      for (final TaggerItem i in _items)
        if (i.stashIdOn(endpoint) == null) i.id,
    ];
    if (ids.isEmpty) return;
    setState(() => _matching = true);
    Failure? failed;
    for (final List<String> chunk in chunkIds(ids, taggerMatchChunk)) {
      final Result<List<List<Map<String, Object?>>>> r = await src.matchScenes(
        endpoint,
        chunk,
      );
      if (!mounted) return;
      if (endpoint != _endpoint) {
        // Another stash-box was chosen meanwhile: its answers are unasked.
        setState(() => _matching = false);
        return;
      }
      switch (r) {
        case Ok<List<List<Map<String, Object?>>>>(:final value):
          setState(() {
            for (int i = 0; i < chunk.length && i < value.length; i++) {
              _matches[chunk[i]] = value[i];
            }
          });
        case Err<List<List<Map<String, Object?>>>>(:final Failure failure):
          failed ??= failure;
      }
    }
    if (!mounted) return;
    setState(() => _matching = false);
    if (failed != null) {
      ref.read(authRecoveryProvider.notifier).report(failed);
      showStashToast(
        context,
        message: AppLocalizations.of(context).taggerMatchFailed,
      );
    }
  }

  Future<void> _open(TaggerItem item) async {
    final String? endpoint = _endpoint;
    if (endpoint == null) return;
    if (_scenes) {
      openEntityEditor(
        context,
        EditTarget.edit(EditEntity.scene, item.id),
        scrape: ScrapeLaunch(endpoint, candidates: _matches[item.id]),
      );
      return;
    }
    final StashBoxInfo box = _boxes.firstWhere(
      (StashBoxInfo b) => b.endpoint == endpoint,
    );
    final bool? saved = await openTagMatch(context, tag: item, box: box);
    if (saved == true && mounted) {
      showStashToast(
        context,
        message: AppLocalizations.of(context).taggerTagSaved(item.name),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    ref.listen<EditEvent?>(editEventsProvider, (EditEvent? _, EditEvent? e) {
      if (e == null || e.type != EditEventType.updated) return;
      if (e.kind != widget.kind) return;
      for (final TaggerItem i in _items) {
        if (e.isAbout(widget.kind, i.id)) unawaited(_reload(i.id));
      }
    });
    return Scaffold(
      key: const ValueKey<String>('tagger-screen'),
      appBar: AppBar(
        leading: IconButton(
          key: const ValueKey<String>('tagger-close'),
          tooltip: l.editClose,
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          _scenes ? l.taggerTitleScenes : l.taggerTitleTags,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: <Widget>[
            if (_matching)
              LinearProgressIndicator(
                key: const ValueKey<String>('tagger-matching'),
                semanticsLabel: l.taggerMatching,
              ),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  // D182 Q2 A: the states crossfade (each carries its own key).
                  child: StashStateSwap(child: _body(l)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _body(AppLocalizations l) {
    if (_loading) {
      return Center(
        key: const ValueKey<String>('tagger-loading'),
        child: StashSpinner(semanticLabel: l.taggerLoading),
      );
    }
    final Failure? f = _failure;
    if (f != null) {
      return StateBlock(
        key: const ValueKey<String>('tagger-error'),
        kind: isConnectivityFailure(f)
            ? StateBlockKind.offline
            : StateBlockKind.error,
        title: l.taggerLoadFailed,
        message: EditStrings.failureMessage(l, f),
        actionLabel: l.browseRetry,
        onAction: () => unawaited(_load()),
      );
    }
    final String? endpoint = _endpoint;
    if (endpoint == null) {
      return StateBlock(
        key: const ValueKey<String>('tagger-no-box'),
        kind: StateBlockKind.empty,
        icon: Icons.cloud_off_outlined,
        title: l.taggerNoBoxTitle,
        message: l.taggerNoBoxBody,
      );
    }
    final SessionImageLoader? images = ref.watch(sessionImageLoaderProvider);
    final int untagged = _items
        .where((TaggerItem i) => i.stashIdOn(endpoint) == null)
        .length;
    return ListView.builder(
      key: const ValueKey<String>('tagger-list'),
      padding: const EdgeInsets.only(bottom: StashTokens.space5),
      itemCount: _items.length + 1,
      itemBuilder: (BuildContext c, int i) {
        if (i == 0) {
          return _TaggerHeader(
            boxes: _boxes,
            endpoint: endpoint,
            onEndpoint: _setEndpoint,
            summary: l.taggerSummary(
              _items.length,
              EditStrings.number(l, _items.length),
              untagged,
            ),
            findLabel: _scenes ? l.taggerFindMatches : null,
            onFind: _scenes && !_matching && untagged > 0
                ? () => unawaited(_findMatches())
                : null,
          );
        }
        final TaggerItem item = _items[i - 1];
        return MediaListRow(
          key: ValueKey<String>('tagger-item-${item.id}'),
          title: item.name.isEmpty ? l.mergeUntitled(item.id) : item.name,
          subtitle: _scenes
              ? item.path
              : (item.aliases.isEmpty ? null : item.aliases.join(', ')),
          meta: _status(l, item, endpoint),
          placeholderSeed: item.id,
          image: images?.provider(item.imageUrl),
          onTap: () => unawaited(_open(item)),
          trailing: const <Widget>[
            ExcludeSemantics(child: Icon(Icons.chevron_right_rounded)),
          ],
        );
      },
    );
  }

  String _status(AppLocalizations l, TaggerItem item, String endpoint) {
    final String? id = item.stashIdOn(endpoint);
    if (id != null) return l.taggerTagged(id);
    if (!_scenes) return l.taggerNotTagged;
    final List<Map<String, Object?>>? m = _matches[item.id];
    if (m == null) return l.taggerNotSearched;
    if (m.isEmpty) return l.taggerNoMatch;
    final Object? title = m.first['title'];
    return m.length == 1 && title is String && title.isNotEmpty
        ? l.taggerOneMatch(title)
        : l.taggerMatches(m.length);
  }
}

/// Stash-box choice, what the list holds, and (scenes) "Find matches".
class _TaggerHeader extends StatelessWidget {
  const _TaggerHeader({
    required this.boxes,
    required this.endpoint,
    required this.onEndpoint,
    required this.summary,
    required this.findLabel,
    required this.onFind,
  });

  final List<StashBoxInfo> boxes;
  final String endpoint;
  final ValueChanged<String> onEndpoint;
  final String summary;
  final String? findLabel;
  final VoidCallback? onFind;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    final StashBoxInfo box = boxes.firstWhere(
      (StashBoxInfo b) => b.endpoint == endpoint,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        StashTokens.space4,
        StashTokens.space3,
        StashTokens.space4,
        StashTokens.space3,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Wrap(
            spacing: StashTokens.space2,
            runSpacing: StashTokens.space2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              Text(l.taggerStashBox, style: t.labelLarge),
              if (boxes.length == 1)
                Text(
                  box.label,
                  key: const ValueKey<String>('tagger-box'),
                  style: t.bodyMedium,
                )
              else
                for (final StashBoxInfo b in boxes)
                  StashChip(
                    key: ValueKey<String>('tagger-box-${b.endpoint}'),
                    label: b.label,
                    selected: b.endpoint == endpoint,
                    onSelected: (bool _) => onEndpoint(b.endpoint),
                  ),
            ],
          ),
          const SizedBox(height: StashTokens.space2),
          Text(summary, style: t.bodySmall?.copyWith(color: p.textMuted)),
          if (findLabel != null) ...<Widget>[
            const SizedBox(height: StashTokens.space3),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: StashButton(
                key: const ValueKey<String>('tagger-find'),
                label: findLabel!,
                icon: Icons.fingerprint_rounded,
                variant: StashButtonVariant.outline,
                onPressed: onFind,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
