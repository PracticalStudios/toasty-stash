/// Scraping into an editor's draft (P3.4, D7 / D8 / D15; prototype
/// `openScrape`, Stash web UI scrape menus and scrape dialog).
///
/// Steps, all in one full-screen page above the editor:
/// 1. **Source** — the server's stash-boxes (the tagger query, scenes and
///    performers, only when one is configured) and scrapers for the kind:
///    "Match" (the stored item or the draft's values), "Search" (a text
///    query), and "From a link" (a page URL).
/// 2. **Search / results** — the candidates; a scraper's candidate is
///    fetched in full before the compare (web UI `scrapeFromQuery`).
/// 3. **Compare** — field by field, the draft's value next to the scraped
///    one, each with a switch; Apply puts the picked values (and images,
///    as URLs) into the draft. Nothing is saved until the user saves.
///
/// Every request goes to the Stash server only; the server reaches the
/// scraper sites and stash-boxes, and downloads remote images on save.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/router/push_transition.dart';
import '../../../app/session/image_providers.dart';
import '../../../app/session/session_providers.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/offline/connectivity.dart';
import '../../../core/result.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../connection/auth_recovery.dart';
import '../data/edit_source.dart';
import '../data/scrape_source.dart';
import '../domain/edit_fields.dart';
import '../domain/scrape_mapping.dart';
import '../state/edit_events.dart';
import 'edit_strings.dart';
import 'edit_value_text.dart';

part 'scrape_screen_views.dart';

/// Opens the scrape page for an editor of [kind] ([itemId] null while
/// creating). [current] is the draft in stored form, [pendingImages] its
/// scraped images, [imageSlots] the image fields the server accepts.
/// [launch] starts a stash-box match at once (the batch tagger, D8).
/// Returns what to put into the draft, or null when closed.
Future<ScrapeApplication?> openScrapeScreen(
  BuildContext context, {
  required EditEntity kind,
  String? itemId,
  required List<EditFieldSpec> fields,
  required Map<String, Object?> current,
  Map<String, String> pendingImages = const <String, String>{},
  List<String>? imageSlots,
  ScrapeLaunch? launch,
}) => Navigator.of(context, rootNavigator: true).push<ScrapeApplication>(
  StashPushRoute<ScrapeApplication>(
    context: context,
    fullscreenDialog: true,
    builder: (BuildContext _) => ScrapeScreen(
      kind: kind,
      itemId: itemId,
      fields: fields,
      current: current,
      pendingImages: pendingImages,
      imageSlots: imageSlots,
      launch: launch,
    ),
  ),
);

/// A stash-box match the scrape page starts by itself (the batch tagger,
/// D8): the stored item's fingerprints on [endpoint]. [candidates], when
/// the tagger already has them (raw `ScrapedScene` JSON), are shown
/// without asking the server again.
class ScrapeLaunch {
  const ScrapeLaunch(this.endpoint, {this.candidates});

  final String endpoint;
  final List<Map<String, Object?>>? candidates;
}

/// How a source is used.
enum ScrapeMode {
  /// The stored item or the draft's values (scraper fragment / id lookup,
  /// stash-box fingerprints).
  match,

  /// A text search.
  search,
}

enum _Step { sources, search, results, compare }

/// The scrape page (see the library comment).
class ScrapeScreen extends ConsumerStatefulWidget {
  const ScrapeScreen({
    super.key,
    required this.kind,
    required this.itemId,
    required this.fields,
    required this.current,
    this.pendingImages = const <String, String>{},
    this.imageSlots,
    this.launch,
  });

  final EditEntity kind;
  final String? itemId;
  final List<EditFieldSpec> fields;
  final Map<String, Object?> current;
  final Map<String, String> pendingImages;
  final List<String>? imageSlots;
  final ScrapeLaunch? launch;

  @override
  ConsumerState<ScrapeScreen> createState() => _ScrapeScreenState();
}

/// One usable source row.
class _SourceEntry {
  const _SourceEntry(this.ref, this.name, this.mode, {this.fullFetch = false});

  final ScrapeSourceRef ref;
  final String name;
  final ScrapeMode mode;

  /// A picked search result is fetched in full with a fragment scrape.
  final bool fullFetch;

  String get key =>
      'scrape-source-${ref.isStashBox ? 'box' : 'scraper'}-'
      '${ref.stashBoxEndpoint ?? ref.scraperId}-${mode.name}';
}

class _ScrapeScreenState extends ConsumerState<ScrapeScreen> {
  final TextEditingController _query = TextEditingController();
  final TextEditingController _url = TextEditingController();

  _Step _step = _Step.sources;
  bool _loadingSources = true;
  Failure? _sourcesFailure;
  List<ScraperInfo> _scrapers = const <ScraperInfo>[];
  List<StashBoxInfo> _boxes = const <StashBoxInfo>[];

  _SourceEntry? _source;
  bool _busy = false;
  Failure? _failure;

  /// Results of the last search or match (raw JSON and mapped).
  List<Map<String, Object?>> _raw = const <Map<String, Object?>>[];
  List<ScrapedValues> _results = const <ScrapedValues>[];

  /// The compare came from the results list (Back returns there).
  bool _fromResults = false;
  ScrapedValues? _chosen;
  List<ScrapeCompareRow> _rows = const <ScrapeCompareRow>[];
  Set<String> _picked = <String>{};
  int _request = 0;

  EditEntity get _kind => widget.kind;

  @override
  void initState() {
    super.initState();
    dropSettingsFailureOnOpen(
      ProviderScope.containerOf(context, listen: false),
    );
    final Object? name = widget.current['title'] ?? widget.current['name'];
    _query.text = name is String ? name : '';
    final Object? urls = widget.current['urls'];
    if (urls is List && urls.isNotEmpty) _url.text = '${urls.first}';
    unawaited(_loadSources());
  }

  @override
  void dispose() {
    _query.dispose();
    _url.dispose();
    super.dispose();
  }

  ScrapeSource? get _src => ref.read(scrapeSourceProvider);

  Future<void> _loadSources() async {
    final ScrapeSource? src = _src;
    if (src == null) return;
    setState(() {
      _loadingSources = true;
      _sourcesFailure = null;
    });
    final bool boxes = stashBoxQueryAvailable(
      ref.read(capabilitiesProvider).value?.valueOrNull,
      _kind,
    );
    final Future<Result<List<ScraperInfo>>> scrapers = src.scrapers(_kind);
    final Result<List<StashBoxInfo>> b = boxes
        ? await src.stashBoxes()
        : const Ok<List<StashBoxInfo>>(<StashBoxInfo>[]);
    final Result<List<ScraperInfo>> s = await scrapers;
    if (!mounted) return;
    final Failure? f = s.failureOrNull;
    if (f != null) ref.read(authRecoveryProvider.notifier).report(f);
    setState(() {
      _loadingSources = false;
      _sourcesFailure = f;
      _scrapers = s.valueOrNull ?? const <ScraperInfo>[];
      // A stash-box list that failed only hides the stash-box rows.
      _boxes = b.valueOrNull ?? const <StashBoxInfo>[];
    });
    _startLaunch();
  }

  /// Runs [ScrapeScreen.launch] once the sources are known: its
  /// candidates when given, else the stash-box match.
  void _startLaunch() {
    final ScrapeLaunch? launch = widget.launch;
    if (launch == null || _launched) return;
    _launched = true;
    final _SourceEntry? e = _entries()
        .where(
          (_SourceEntry e) =>
              e.mode == ScrapeMode.match &&
              e.ref.stashBoxEndpoint == launch.endpoint,
        )
        .firstOrNull;
    if (e == null) return;
    final List<Map<String, Object?>>? given = launch.candidates;
    if (given == null) {
      _choose(e);
      return;
    }
    _source = e;
    _handle(e, Ok<List<Map<String, Object?>>>(given), fromSearch: false);
  }

  bool _launched = false;

  /// Every usable source row for this kind, stash-boxes first.
  List<_SourceEntry> _entries() {
    final bool stored = widget.itemId != null;
    return <_SourceEntry>[
      for (final StashBoxInfo b in _boxes) ...<_SourceEntry>[
        if (_kind == EditEntity.scene && stored)
          _SourceEntry(
            ScrapeSourceRef.stashBox(b.endpoint),
            b.label,
            ScrapeMode.match,
          ),
        _SourceEntry(
          ScrapeSourceRef.stashBox(b.endpoint),
          b.label,
          ScrapeMode.search,
        ),
      ],
      for (final ScraperInfo s in _scrapers) ...<_SourceEntry>[
        if (s.methods.contains(ScrapeMethod.fragment) &&
            (stored ||
                _kind == EditEntity.performer ||
                _kind == EditEntity.scene))
          _SourceEntry(ScrapeSourceRef.scraper(s.id), s.name, ScrapeMode.match),
        if (s.methods.contains(ScrapeMethod.name) &&
            (_kind == EditEntity.scene || _kind == EditEntity.performer))
          _SourceEntry(
            ScrapeSourceRef.scraper(s.id),
            s.name,
            ScrapeMode.search,
            fullFetch: s.methods.contains(ScrapeMethod.fragment),
          ),
      ],
    ];
  }

  bool get _urlScrapable =>
      _scrapers.any((ScraperInfo s) => s.methods.contains(ScrapeMethod.url));

  // ------------------------------------------------------------ actions

  void _choose(_SourceEntry e) {
    _source = e;
    _failure = null;
    if (e.mode == ScrapeMode.search) {
      setState(() {
        _step = _Step.search;
        _results = const <ScrapedValues>[];
        _raw = const <Map<String, Object?>>[];
      });
      return;
    }
    final ScrapeRequest request;
    if (_kind == EditEntity.performer ||
        (widget.itemId == null && !e.ref.isStashBox)) {
      request = ScrapeRequest.fragment(scrapeFragmentOf(_kind, widget.current));
    } else {
      request = ScrapeRequest.item(widget.itemId!);
    }
    unawaited(_run(e, request, fromSearch: false));
  }

  Future<void> _search() async {
    final _SourceEntry? e = _source;
    final String q = _query.text.trim();
    if (e == null || q.isEmpty) return;
    FocusManager.instance.primaryFocus?.unfocus();
    await _run(e, ScrapeRequest.query(q), fromSearch: true);
  }

  Future<void> _run(
    _SourceEntry e,
    ScrapeRequest request, {
    required bool fromSearch,
  }) async {
    final ScrapeSource? src = _src;
    if (src == null) return;
    final int id = ++_request;
    setState(() {
      _busy = true;
      _failure = null;
    });
    final Result<List<Map<String, Object?>>> r = await src.scrape(
      _kind,
      e.ref,
      request,
    );
    if (!mounted || id != _request) return;
    _handle(e, r, fromSearch: fromSearch);
  }

  /// Shows the answer [r] of source [e]: the results, or the compare
  /// right away for a single match from "Match".
  void _handle(
    _SourceEntry e,
    Result<List<Map<String, Object?>>> r, {
    required bool fromSearch,
  }) {
    switch (r) {
      case Err<List<Map<String, Object?>>>(:final Failure failure):
        ref.read(authRecoveryProvider.notifier).report(failure);
        setState(() {
          _busy = false;
          _failure = failure;
          if (!fromSearch) _step = _Step.results;
          _results = const <ScrapedValues>[];
        });
      case Ok<List<Map<String, Object?>>>(
        :final List<Map<String, Object?>> value,
      ):
        final List<ScrapedValues> mapped = <ScrapedValues>[
          for (final Map<String, Object?> raw in value)
            scrapedValuesOf(
              _kind,
              raw,
              stashBoxEndpoint: e.ref.stashBoxEndpoint,
            ),
        ];
        // A single match from "Match" goes straight to the compare.
        if (!fromSearch && mapped.length == 1) {
          setState(() {
            _busy = false;
            _raw = value;
            _results = mapped;
          });
          _compare(mapped.single, fromResults: false);
          return;
        }
        setState(() {
          _busy = false;
          _raw = value;
          _results = mapped;
          _step = _Step.results;
        });
    }
  }

  Future<void> _pick(int index) async {
    final _SourceEntry? e = _source;
    if (e == null) return;
    ScrapedValues chosen = _results[index];
    if (e.fullFetch && !e.ref.isStashBox) {
      final ScrapeSource? src = _src;
      if (src == null) return;
      final int id = ++_request;
      setState(() => _busy = true);
      final Result<List<Map<String, Object?>>> r = await src.scrape(
        _kind,
        e.ref,
        ScrapeRequest.fragment(scrapeFragmentOfResult(_kind, _raw[index])),
      );
      if (!mounted || id != _request) return;
      setState(() => _busy = false);
      final List<Map<String, Object?>>? full = r.valueOrNull;
      if (full != null && full.isNotEmpty) {
        chosen = scrapedValuesOf(_kind, full.first);
      } else if (r.failureOrNull case final Failure f) {
        ref.read(authRecoveryProvider.notifier).report(f);
        final AppLocalizations l = AppLocalizations.of(context);
        showStashToast(context, message: l.scrapeFullFailed);
      }
    }
    _compare(chosen, fromResults: true);
  }

  Future<void> _scrapeUrl() async {
    final ScrapeSource? src = _src;
    final String url = _url.text.trim();
    if (src == null || url.isEmpty) return;
    FocusManager.instance.primaryFocus?.unfocus();
    _source = null;
    final int id = ++_request;
    setState(() {
      _busy = true;
      _failure = null;
    });
    final Result<Map<String, Object?>?> r = await src.scrapeUrl(_kind, url);
    if (!mounted || id != _request) return;
    switch (r) {
      case Err<Map<String, Object?>?>(:final Failure failure):
        ref.read(authRecoveryProvider.notifier).report(failure);
        setState(() {
          _busy = false;
          _failure = failure;
          _results = const <ScrapedValues>[];
          _step = _Step.results;
        });
      case Ok<Map<String, Object?>?>(:final Map<String, Object?>? value):
        setState(() => _busy = false);
        if (value == null) {
          setState(() {
            _results = const <ScrapedValues>[];
            _raw = const <Map<String, Object?>>[];
            _step = _Step.results;
          });
          return;
        }
        _compare(scrapedValuesOf(_kind, value), fromResults: false);
    }
  }

  void _compare(ScrapedValues v, {required bool fromResults}) {
    final List<ScrapeCompareRow> rows = scrapeCompareRows(
      widget.fields,
      widget.current,
      v,
      pendingImages: widget.pendingImages,
      imageSlots: widget.imageSlots,
    );
    setState(() {
      _chosen = v;
      _rows = rows;
      _picked = defaultScrapePicks(rows);
      _fromResults = fromResults;
      _step = _Step.compare;
    });
  }

  /// Names being created from the compare step ("key/name").
  final Set<String> _creating = <String>{};

  /// Whether unmatched names of [key] can be created here: a linked field
  /// whose kind the server lets clients create (Stash's "create missing"
  /// in pickers), and the field is one the editor has.
  bool _canCreate(String key) {
    final EditEntity? kind = scrapeLinkKind(key);
    if (kind == null || !kind.creatable) return false;
    if (!widget.fields.any((EditFieldSpec f) => f.key == key)) return false;
    final EditServerSettings? s = ref.watch(editServerSettingsProvider).value;
    return s == null || !s.createDisabled.contains(kind);
  }

  /// Creates library item [name] for linked field [key] (Stash web UI's
  /// "Create" next to an unmatched scraped performer, tag, studio or
  /// group) and picks it: the compare is worked out again with the new
  /// item in the scraped value; the other picks stay.
  Future<void> _createMissing(String key, String name) async {
    final AppLocalizations l = AppLocalizations.of(context);
    final EditEntity? kind = scrapeLinkKind(key);
    final EditSource? src = ref.read(editSourceProvider);
    final ScrapedValues? v = _chosen;
    final String token = '$key/$name';
    if (kind == null || src == null || v == null) return;
    if (!_creating.add(token)) return;
    setState(() {});
    final Result<EditSnapshot> r = await src.create(kind, <String, Object?>{
      'name': name,
    });
    if (!mounted) return;
    _creating.remove(token);
    switch (r) {
      case Ok<EditSnapshot>(:final EditSnapshot value):
        ref
            .read(editEventsProvider.notifier)
            .report(EditEventType.created, kind, value.id);
        final Set<String> kept = _picked;
        _compare(
          withCreatedLink(v, key, name, value.id),
          fromResults: _fromResults,
        );
        setState(() {
          _picked = <String>{
            for (final ScrapeCompareRow row in _rows)
              if (kept.contains(row.key) || row.key == key) row.key,
          };
        });
        showStashToast(context, message: l.scrapeCreatedPicked(name));
      case Err<EditSnapshot>(:final Failure failure):
        ref.read(authRecoveryProvider.notifier).report(failure);
        setState(() {});
        showStashToast(
          context,
          message: isConnectivityFailure(failure)
              ? l.editSaveOffline
              : l.editPickerCreateFailed(name),
        );
    }
  }

  /// The unmatched names of [key] with a Create button each (when they
  /// can be created here), under the "not in your library" note.
  Widget _missingBlock(AppLocalizations l, String key, List<String> names) {
    final bool create = _canCreate(key);
    return Column(
      key: ValueKey<String>('scrape-missing-block-$key'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _note(
          l.scrapeNotInLibrary(EditStrings.field(l, key), names.join(', ')),
          key: ValueKey<String>('scrape-missing-$key'),
        ),
        if (create)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              StashTokens.space4,
              0,
              StashTokens.space4,
              StashTokens.space2,
            ),
            child: Wrap(
              spacing: StashTokens.space2,
              runSpacing: StashTokens.space2,
              children: <Widget>[
                for (final String n in names)
                  StashButton(
                    key: ValueKey<String>('scrape-create-$key-$n'),
                    label: l.editPickerCreate(n),
                    icon: Icons.add_rounded,
                    variant: StashButtonVariant.outline,
                    size: StashButtonSize.small,
                    loading: _creating.contains('$key/$n'),
                    loadingSemanticLabel: l.scrapeWorking,
                    onPressed: !_creating.contains('$key/$n')
                        ? () => unawaited(_createMissing(key, n))
                        : null,
                  ),
              ],
            ),
          ),
      ],
    );
  }

  void _apply() {
    final ScrapeApplication a = applyScrapePicks(_rows, _picked);
    Navigator.of(context).pop(a.isEmpty ? null : a);
  }

  /// Back goes one step back; from the sources it closes the page.
  void _back() {
    FocusManager.instance.primaryFocus?.unfocus();
    ++_request;
    setState(() {
      _busy = false;
      _failure = null;
      switch (_step) {
        case _Step.sources:
          break;
        case _Step.search:
          _step = _Step.sources;
        case _Step.results:
          _step = _source?.mode == ScrapeMode.search
              ? _Step.search
              : _Step.sources;
        case _Step.compare:
          _step = _fromResults
              ? _Step.results
              : (_source?.mode == ScrapeMode.search
                    ? _Step.search
                    : _Step.sources);
      }
    });
  }

  // ------------------------------------------------------------ build

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final String kind = EditStrings.kind(l, _kind);
    return PopScope<Object?>(
      canPop: _step == _Step.sources,
      onPopInvokedWithResult: (bool didPop, Object? _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        key: const ValueKey<String>('scrape-screen'),
        appBar: AppBar(
          leading: _step == _Step.sources
              ? IconButton(
                  key: const ValueKey<String>('scrape-close'),
                  tooltip: l.editClose,
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.of(context).pop(),
                )
              : IconButton(
                  key: const ValueKey<String>('scrape-back'),
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  icon: const Icon(Icons.arrow_back_rounded),
                  onPressed: _back,
                ),
          title: Text(
            switch (_step) {
              _Step.compare => l.scrapeCompareTitle,
              _Step.search ||
              _Step.results => _source?.name ?? l.scrapeTitle(kind),
              _Step.sources => l.scrapeTitle(kind),
            },
            key: const ValueKey<String>('scrape-title'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        body: SafeArea(
          top: false,
          child: Column(
            children: <Widget>[
              if (_busy)
                LinearProgressIndicator(
                  key: const ValueKey<String>('scrape-busy'),
                  semanticsLabel: l.scrapeWorking,
                ),
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 760),
                    // D182 Q2 A: a step's states crossfade (each carries
                    // its own key); a step change is not a state swap.
                    child: switch (_step) {
                      _Step.sources => StashStateSwap(
                        key: const ValueKey<String>('scrape-sources-swap'),
                        child: _sourcesView(l, kind),
                      ),
                      _Step.search => _searchView(l),
                      _Step.results => StashStateSwap(
                        key: const ValueKey<String>('scrape-results-swap'),
                        child: _resultsView(l),
                      ),
                      _Step.compare => _compareView(l),
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: _step == _Step.compare && _rows.isNotEmpty
            ? _ApplyBar(
                label: l.scrapeApply(_picked.length),
                note: l.scrapeApplyNote,
                onApply: _picked.isEmpty ? null : _apply,
              )
            : null,
      ),
    );
  }

  /// [setState] for the step views in `scrape_screen_views.dart`.
  void _update(VoidCallback fn) => setState(fn);
}
