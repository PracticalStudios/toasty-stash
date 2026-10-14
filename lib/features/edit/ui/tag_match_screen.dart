/// Matching one tag to a stash-box tag (D17; Stash web UI `TagTagger`
/// search + "Update Tag" dialog), from the tag tagger.
///
/// 1. **Search**: the tag's name (or its stash ID when it already has one
///    on this stash-box, the web UI's "Refresh") is asked of the
///    stash-box (`scrapeSingleTag`).
/// 2. **Results**: the stash-box tags found; one found by stash ID goes
///    straight to the compare.
/// 3. **Compare**: the values that would change (name, description, new
///    aliases, a parent that is in the library), each with a switch, and
///    the stash ID that is always written. Save runs one `tagUpdate`.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/router/push_transition.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/offline/connectivity.dart';
import '../../../core/result.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../connection/auth_recovery.dart';
import '../data/edit_source.dart';
import '../data/tagger_source.dart';
import '../domain/tag_match.dart';
import '../state/edit_events.dart';
import 'edit_strings.dart';

/// Opens the match page of [tag] on [box]; true when it was saved.
Future<bool?> openTagMatch(
  BuildContext context, {
  required TaggerItem tag,
  required StashBoxInfo box,
}) => Navigator.of(context, rootNavigator: true).push<bool>(
  StashPushRoute<bool>(
    context: context,
    fullscreenDialog: true,
    builder: (BuildContext _) => TagMatchScreen(tag: tag, box: box),
  ),
);

/// The match page (see the library comment).
class TagMatchScreen extends ConsumerStatefulWidget {
  const TagMatchScreen({super.key, required this.tag, required this.box});

  final TaggerItem tag;
  final StashBoxInfo box;

  @override
  ConsumerState<TagMatchScreen> createState() => _TagMatchScreenState();
}

class _TagMatchScreenState extends ConsumerState<TagMatchScreen> {
  late final TextEditingController _query = TextEditingController(
    text: widget.tag.stashIdOn(widget.box.endpoint) ?? widget.tag.name,
  );
  bool _busy = false;
  bool _saving = false;
  Failure? _failure;
  List<ScrapedTagMatch>? _results;
  ScrapedTagMatch? _chosen;
  Set<TagMatchField> _kept = <TagMatchField>{};
  int _request = 0;

  TaggerItem get _tag => widget.tag;

  @override
  void initState() {
    super.initState();
    unawaited(_search());
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final TaggerSource? src = ref.read(taggerSourceProvider);
    final String q = _query.text.trim();
    if (src == null || q.isEmpty) return;
    FocusManager.instance.primaryFocus?.unfocus();
    final int id = ++_request;
    setState(() {
      _busy = true;
      _failure = null;
      _chosen = null;
    });
    final Result<List<ScrapedTagMatch>> r = await src.searchTags(
      widget.box.endpoint,
      q,
    );
    if (!mounted || id != _request) return;
    switch (r) {
      case Ok<List<ScrapedTagMatch>>(:final value):
        setState(() {
          _busy = false;
          _results = value;
        });
        final bool byId = q == _tag.stashIdOn(widget.box.endpoint);
        if (byId && value.length == 1) _pick(value.single);
      case Err<List<ScrapedTagMatch>>(:final Failure failure):
        ref.read(authRecoveryProvider.notifier).report(failure);
        setState(() {
          _busy = false;
          _failure = failure;
          _results = null;
        });
    }
  }

  void _pick(ScrapedTagMatch m) => setState(() {
    _chosen = m;
    _kept = tagMatchFields(_tag, m).toSet();
  });

  Future<void> _save() async {
    final AppLocalizations l = AppLocalizations.of(context);
    final EditSource? src = ref.read(editSourceProvider);
    final ScrapedTagMatch? m = _chosen;
    if (src == null || m == null || _saving) return;
    setState(() => _saving = true);
    final Result<EditSnapshot> r = await src.update(
      EditEntity.tag,
      _tag.id,
      tagMatchInput(_tag, m, widget.box.endpoint, _kept, DateTime.now()),
    );
    if (!mounted) return;
    switch (r) {
      case Ok<EditSnapshot>():
        ref
            .read(editEventsProvider.notifier)
            .report(EditEventType.updated, EditEntity.tag, _tag.id);
        Navigator.of(context).pop(true);
      case Err<EditSnapshot>(:final Failure failure):
        ref.read(authRecoveryProvider.notifier).report(failure);
        setState(() => _saving = false);
        showStashToast(
          context,
          message: failure.message.contains('UNIQUE constraint')
              ? l.taggerNameTaken(m.name)
              : (isConnectivityFailure(failure)
                    ? l.editSaveOffline
                    : l.taggerSaveFailed),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final bool comparing = _chosen != null;
    return PopScope<Object?>(
      canPop: !comparing && !_saving,
      onPopInvokedWithResult: (bool didPop, Object? _) {
        if (!didPop && !_saving) setState(() => _chosen = null);
      },
      child: Scaffold(
        key: const ValueKey<String>('tag-match-screen'),
        appBar: AppBar(
          leading: comparing
              ? IconButton(
                  key: const ValueKey<String>('tag-match-back'),
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  icon: const Icon(Icons.arrow_back_rounded),
                  onPressed: _saving
                      ? null
                      : () => setState(() => _chosen = null),
                )
              : IconButton(
                  key: const ValueKey<String>('tag-match-close'),
                  tooltip: l.editClose,
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.of(context).pop(),
                ),
          title: Text(
            comparing ? l.scrapeCompareTitle : l.taggerMatchTitle(_tag.name),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        body: SafeArea(
          top: false,
          child: Column(
            children: <Widget>[
              if (_busy)
                LinearProgressIndicator(semanticsLabel: l.taggerSearching),
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 760),
                    child: comparing ? _compare(l, _chosen!) : _searchView(l),
                  ),
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: comparing
            ? _SaveBar(
                note: l.taggerSaveNote(widget.box.label),
                label: l.editSave,
                saving: _saving,
                onSave: _chosen?.remoteId != null
                    ? () => unawaited(_save())
                    : null,
              )
            : null,
      ),
    );
  }

  Widget _searchView(AppLocalizations l) {
    final StashPalette p = StashPalette.of(context);
    final List<ScrapedTagMatch>? results = _results;
    final Failure? f = _failure;
    return ListView(
      key: const ValueKey<String>('tag-match-list'),
      padding: const EdgeInsets.only(bottom: StashTokens.space5),
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(
            StashTokens.space4,
            StashTokens.space3,
            StashTokens.space4,
            StashTokens.space2,
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: TextField(
                  key: const ValueKey<String>('tag-match-query'),
                  controller: _query,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (String _) => unawaited(_search()),
                  decoration: InputDecoration(
                    labelText: l.taggerSearchLabel(widget.box.label),
                  ),
                ),
              ),
              const SizedBox(width: StashTokens.space2),
              StashButton(
                key: const ValueKey<String>('tag-match-search'),
                label: l.taggerSearch,
                variant: StashButtonVariant.tonal,
                onPressed: _busy ? null : () => unawaited(_search()),
              ),
            ],
          ),
        ),
        if (f != null)
          StateBlock(
            key: const ValueKey<String>('tag-match-error'),
            kind: isConnectivityFailure(f)
                ? StateBlockKind.offline
                : StateBlockKind.error,
            title: l.taggerSearchFailed,
            message: EditStrings.failureMessage(l, f),
            compact: true,
            actionLabel: l.browseRetry,
            onAction: () => unawaited(_search()),
          )
        else if (results != null && results.isEmpty)
          Padding(
            key: const ValueKey<String>('tag-match-none'),
            padding: const EdgeInsets.all(StashTokens.space4),
            child: Text(
              l.taggerNoResults,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: p.textMuted),
            ),
          )
        else if (results != null)
          for (int i = 0; i < results.length; i++)
            ListTile(
              key: ValueKey<String>('tag-match-result-$i'),
              leading: const Icon(Icons.sell_outlined),
              title: Text(results[i].name),
              subtitle: _resultLine(l, results[i]),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => _pick(results[i]),
            ),
      ],
    );
  }

  Widget? _resultLine(AppLocalizations l, ScrapedTagMatch m) {
    final List<String> parts = <String>[
      if (m.description?.trim().isNotEmpty ?? false) m.description!.trim(),
      if (m.aliases.isNotEmpty) l.taggerAliases(m.aliases.join(', ')),
      if (m.storedId != null && m.storedId != _tag.id) l.taggerInLibrary,
    ];
    return parts.isEmpty
        ? null
        : Text(parts.join(' · '), maxLines: 2, overflow: TextOverflow.ellipsis);
  }

  Widget _compare(AppLocalizations l, ScrapedTagMatch m) {
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    final List<TagMatchField> offered = tagMatchFields(_tag, m);
    String value(TagMatchField f) => switch (f) {
      TagMatchField.name => l.taggerChange(_tag.name, m.name),
      TagMatchField.description => m.description ?? '',
      TagMatchField.aliases => m.aliases.join(', '),
      TagMatchField.parent => m.parentName ?? '',
    };
    String label(TagMatchField f) => switch (f) {
      TagMatchField.name => l.taggerFieldName,
      TagMatchField.description => l.taggerFieldDescription,
      TagMatchField.aliases => l.taggerFieldAliases,
      TagMatchField.parent => l.taggerFieldParent,
    };
    final bool parentMissing =
        m.parentName != null &&
        m.parentStoredId == null &&
        m.parentName!.trim().isNotEmpty;
    return ListView(
      key: const ValueKey<String>('tag-match-compare'),
      padding: const EdgeInsets.only(bottom: StashTokens.space5),
      children: <Widget>[
        ListTile(
          key: const ValueKey<String>('tag-match-stash-id'),
          leading: const Icon(Icons.link_rounded),
          title: Text(l.taggerStashIdRow(widget.box.label)),
          subtitle: Text(m.remoteId ?? l.taggerNoRemoteId),
        ),
        for (final TagMatchField f in offered)
          SwitchListTile(
            key: ValueKey<String>('tag-match-field-${f.name}'),
            value: _kept.contains(f),
            title: Text(label(f)),
            subtitle: Text(
              value(f),
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
            ),
            onChanged: _saving
                ? null
                : (bool v) => setState(() {
                    if (v) {
                      _kept.add(f);
                    } else {
                      _kept.remove(f);
                    }
                  }),
          ),
        if (offered.isEmpty)
          Padding(
            key: const ValueKey<String>('tag-match-same'),
            padding: const EdgeInsets.all(StashTokens.space4),
            child: Text(
              l.taggerNothingElse,
              style: t.bodySmall?.copyWith(color: p.textMuted),
            ),
          ),
        if (parentMissing)
          Padding(
            key: const ValueKey<String>('tag-match-parent-missing'),
            padding: const EdgeInsets.all(StashTokens.space4),
            child: Text(
              l.taggerParentMissing(m.parentName!),
              style: t.bodySmall?.copyWith(color: p.textMuted),
            ),
          ),
      ],
    );
  }
}

/// Bottom bar of the compare: what saving does, and Save.
class _SaveBar extends StatelessWidget {
  const _SaveBar({
    required this.note,
    required this.label,
    required this.saving,
    required this.onSave,
  });

  final String note;
  final String label;
  final bool saving;
  final VoidCallback? onSave;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: p.raised,
        border: Border(top: BorderSide(color: p.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: StashTokens.space4,
            vertical: StashTokens.space2,
          ),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: StashTokens.space3,
            runSpacing: StashTokens.space2,
            children: <Widget>[
              Text(
                note,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: p.textMuted),
              ),
              StashButton(
                key: const ValueKey<String>('tag-match-save'),
                label: label,
                icon: Icons.check_rounded,
                variant: StashButtonVariant.filled,
                loading: saving,
                loadingSemanticLabel: label,
                onPressed: onSave,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
