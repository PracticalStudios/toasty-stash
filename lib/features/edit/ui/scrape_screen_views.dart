// The scrape screen's step views (sources, search, results, compare) and
// its apply bar; split out of scrape_screen.dart by job (B2-10).
part of 'scrape_screen.dart';

extension _ScrapeViews on _ScrapeScreenState {
  Widget _header(String text, {Key? key}) {
    final StashPalette p = StashPalette.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        StashTokens.space4,
        StashTokens.space4,
        StashTokens.space4,
        StashTokens.space2,
      ),
      child: Semantics(
        header: true,
        child: Text(
          text.toUpperCase(),
          key: key,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: p.textMuted,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }

  Widget _note(String text, {Key? key}) {
    final StashPalette p = StashPalette.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        StashTokens.space4,
        0,
        StashTokens.space4,
        StashTokens.space2,
      ),
      child: Text(
        text,
        key: key,
        style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(color: p.textMuted),
      ),
    );
  }

  Widget _sourcesView(AppLocalizations l, String kind) {
    if (_loadingSources) {
      return Center(
        key: const ValueKey<String>('scrape-loading'),
        child: StashSpinner(semanticLabel: l.scrapeWorking),
      );
    }
    final Failure? f = _sourcesFailure;
    if (f != null && _boxes.isEmpty) {
      return StateBlock(
        key: const ValueKey<String>('scrape-sources-error'),
        kind: isConnectivityFailure(f)
            ? StateBlockKind.offline
            : StateBlockKind.error,
        title: l.scrapeSourcesFailed,
        message: EditStrings.failureMessage(l, f),
        actionLabel: l.browseRetry,
        onAction: () => unawaited(_loadSources()),
      );
    }
    final List<_SourceEntry> entries = _entries();
    final List<_SourceEntry> boxes = <_SourceEntry>[
      for (final _SourceEntry e in entries)
        if (e.ref.isStashBox) e,
    ];
    final List<_SourceEntry> scrapers = <_SourceEntry>[
      for (final _SourceEntry e in entries)
        if (!e.ref.isStashBox) e,
    ];
    if (entries.isEmpty && !_urlScrapable) {
      return StateBlock(
        key: const ValueKey<String>('scrape-empty'),
        kind: StateBlockKind.empty,
        icon: Icons.travel_explore_rounded,
        title: l.scrapeNoSources(EditStrings.kinds(l, _kind)),
        message: l.scrapeNoSourcesBody,
      );
    }
    final bool enabled = !_busy;
    return ListView(
      key: const ValueKey<String>('scrape-sources'),
      padding: const EdgeInsets.only(bottom: StashTokens.space5),
      children: <Widget>[
        if (boxes.isNotEmpty) ...<Widget>[
          _header(
            l.scrapeStashBoxSection,
            key: const ValueKey<String>('scrape-section-stashbox'),
          ),
          _note(l.scrapeStashBoxNote(kind)),
          for (final _SourceEntry e in boxes) _sourceTile(l, e, enabled),
        ],
        if (scrapers.isNotEmpty) ...<Widget>[
          _header(
            l.scrapeScrapersSection,
            key: const ValueKey<String>('scrape-section-scrapers'),
          ),
          for (final _SourceEntry e in scrapers) _sourceTile(l, e, enabled),
        ],
        if (_urlScrapable) ...<Widget>[
          _header(
            l.scrapeUrlSection,
            key: const ValueKey<String>('scrape-section-url'),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: StashTokens.space4),
            child: TextField(
              key: const ValueKey<String>('scrape-url-field'),
              controller: _url,
              enabled: enabled,
              keyboardType: TextInputType.url,
              textInputAction: TextInputAction.go,
              onSubmitted: (_) => unawaited(_scrapeUrl()),
              decoration: InputDecoration(
                labelText: l.scrapeUrlLabel,
                hintText: 'https://',
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(StashTokens.space4),
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: StashButton(
                key: const ValueKey<String>('scrape-url-go'),
                label: l.scrapeUrlGo,
                icon: Icons.link_rounded,
                onPressed: enabled ? () => unawaited(_scrapeUrl()) : null,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _sourceTile(AppLocalizations l, _SourceEntry e, bool enabled) {
    final String kind = EditStrings.kind(l, _kind);
    final String title = switch ((e.mode, e.ref.isStashBox)) {
      (ScrapeMode.match, true) => l.scrapeFingerprints(e.name),
      (ScrapeMode.match, false) => l.scrapeMatchWith(e.name),
      (ScrapeMode.search, _) => l.scrapeSearchOn(e.name),
    };
    final String subtitle = switch (e.mode) {
      ScrapeMode.match when e.ref.isStashBox => l.scrapeFingerprintsNote,
      ScrapeMode.match => l.scrapeMatchNote(kind),
      ScrapeMode.search => l.scrapeSearchNote,
    };
    return ListTile(
      key: ValueKey<String>(e.key),
      enabled: enabled,
      leading: Icon(
        e.mode == ScrapeMode.search
            ? Icons.search_rounded
            : (e.ref.isStashBox
                  ? Icons.fingerprint_rounded
                  : Icons.auto_fix_high_rounded),
      ),
      title: Text(title),
      subtitle: Text(subtitle),
      onTap: () => _choose(e),
    );
  }

  Widget _searchView(AppLocalizations l) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      Padding(
        padding: const EdgeInsets.all(StashTokens.space4),
        child: Wrap(
          spacing: StashTokens.space3,
          runSpacing: StashTokens.space3,
          crossAxisAlignment: WrapCrossAlignment.center,
          alignment: WrapAlignment.end,
          children: <Widget>[
            TextField(
              key: const ValueKey<String>('scrape-query'),
              controller: _query,
              autofocus: _query.text.isEmpty,
              enabled: !_busy,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => unawaited(_search()),
              decoration: InputDecoration(
                labelText: l.scrapeQueryLabel,
                prefixIcon: const Icon(Icons.search_rounded),
              ),
            ),
            StashButton(
              key: const ValueKey<String>('scrape-search'),
              label: l.scrapeSearchButton,
              variant: StashButtonVariant.filled,
              loading: _busy,
              loadingSemanticLabel: l.scrapeWorking,
              onPressed: _busy ? null : () => unawaited(_search()),
            ),
          ],
        ),
      ),
      if (_failure != null) Expanded(child: _failureBlock(l)),
    ],
  );

  Widget _failureBlock(AppLocalizations l) {
    final Failure f = _failure!;
    return StateBlock(
      key: const ValueKey<String>('scrape-error'),
      kind: isConnectivityFailure(f)
          ? StateBlockKind.offline
          : StateBlockKind.error,
      title: l.scrapeFailed,
      message: EditStrings.failureMessage(l, f),
      compact: true,
    );
  }

  Widget _resultsView(AppLocalizations l) {
    if (_failure != null) return _failureBlock(l);
    if (_results.isEmpty) {
      return StateBlock(
        key: const ValueKey<String>('scrape-no-results'),
        kind: StateBlockKind.empty,
        icon: Icons.search_off_rounded,
        title: l.scrapeNoResults,
        message: l.scrapeNoResultsBody,
      );
    }
    final StashPalette p = StashPalette.of(context);
    return ListView.separated(
      key: const ValueKey<String>('scrape-results'),
      padding: const EdgeInsets.symmetric(vertical: StashTokens.space2),
      itemCount: _results.length + 1,
      separatorBuilder: (BuildContext _, int i) =>
          i == 0 ? const SizedBox.shrink() : const Divider(height: 1),
      itemBuilder: (BuildContext c, int i) {
        if (i == 0) {
          return _note(
            l.scrapeResultCount(_results.length),
            key: const ValueKey<String>('scrape-result-count'),
          );
        }
        final ScrapedValues r = _results[i - 1];
        final String title = r.label.isEmpty ? l.scrapeUntitled : r.label;
        return ListTile(
          key: ValueKey<String>('scrape-result-${i - 1}'),
          enabled: !_busy,
          leading: r.thumbnail == null
              ? Icon(Icons.image_not_supported_outlined, color: p.textMuted)
              : ScrapedImage(
                  url: r.thumbnail!,
                  width: 72,
                  aspect: _kind == EditEntity.performer ? 3 / 4 : 16 / 9,
                ),
          title: Text(title, maxLines: 2, overflow: TextOverflow.ellipsis),
          subtitle: r.subtitle == null
              ? null
              : Text(r.subtitle!, maxLines: 2, overflow: TextOverflow.ellipsis),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => unawaited(_pick(i - 1)),
        );
      },
    );
  }

  Widget _compareView(AppLocalizations l) {
    final ScrapedValues? v = _chosen;
    final List<Widget> missing = <Widget>[
      if (v != null)
        for (final MapEntry<String, List<String>> e in v.missing.entries)
          _missingBlock(l, e.key, e.value),
    ];
    if (_rows.isEmpty) {
      return ListView(
        key: const ValueKey<String>('scrape-compare'),
        children: <Widget>[
          StateBlock(
            key: const ValueKey<String>('scrape-nothing-new'),
            kind: StateBlockKind.empty,
            icon: Icons.check_circle_outline_rounded,
            title: l.scrapeNothingNew,
            message: l.scrapeNothingNewBody,
            compact: true,
          ),
          ...missing,
        ],
      );
    }
    final bool all = _picked.length == _rows.length;
    return ListView(
      key: const ValueKey<String>('scrape-compare'),
      padding: const EdgeInsets.only(bottom: StashTokens.space5),
      children: <Widget>[
        if (v != null && v.label.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              StashTokens.space4,
              StashTokens.space4,
              StashTokens.space4,
              0,
            ),
            child: Text(
              v.label,
              key: const ValueKey<String>('scrape-compare-label'),
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        CheckboxListTile(
          key: const ValueKey<String>('scrape-pick-all'),
          value: all,
          title: Text(l.scrapePickAll),
          onChanged: (bool? on) => _update(
            () => _picked = on == true
                ? <String>{for (final ScrapeCompareRow r in _rows) r.key}
                : <String>{},
          ),
        ),
        const Divider(height: 1),
        for (final ScrapeCompareRow r in _rows) _compareRow(l, r),
        ...missing,
      ],
    );
  }

  String _imageSlotLabel(AppLocalizations l, String slot) => switch (slot) {
    'cover_image' => l.scrapeImageCover,
    'front_image' => l.scrapeImageFront,
    'back_image' => l.scrapeImageBack,
    _ => l.scrapeImage,
  };

  Widget _compareRow(AppLocalizations l, ScrapeCompareRow r) {
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    final bool on = _picked.contains(r.key);
    final EditFieldSpec? f = r.spec;
    final String label = f == null
        ? _imageSlotLabel(l, r.key)
        : EditStrings.field(l, r.key);
    final Widget now;
    final Widget next;
    if (r.imageSlot) {
      final String url = '${r.scraped}';
      final String? host = remoteImageHost(
        url,
        ref.read(sessionImageLoaderProvider),
      );
      now = Text(
        r.current == null ? l.scrapeImageKeep : l.scrapeImagePendingOther,
        style: t.bodySmall?.copyWith(color: p.textMuted),
      );
      next = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          ScrapedImage(
            url: url,
            width: 120,
            aspect: r.key == 'image' ? 3 / 4 : 16 / 9,
            semanticLabel: label,
          ),
          if (host != null)
            Padding(
              padding: const EdgeInsets.only(top: StashTokens.space1),
              child: Text(
                l.scrapeImageRemote(host),
                style: t.bodySmall?.copyWith(color: p.textMuted),
              ),
            ),
        ],
      );
    } else {
      now = Text(
        describeEditValue(l, f!, r.current, empty: l.scrapeEmptyValue),
        maxLines: 4,
        overflow: TextOverflow.ellipsis,
        style: t.bodyMedium?.copyWith(
          color: p.textMuted,
          decoration: on && !r.currentEmpty ? TextDecoration.lineThrough : null,
        ),
      );
      next = Text(
        describeEditValue(l, f, r.scraped, empty: l.scrapeEmptyValue),
        maxLines: 6,
        overflow: TextOverflow.ellipsis,
        style: t.bodyMedium?.copyWith(fontWeight: on ? FontWeight.w600 : null),
      );
    }
    return MergeSemantics(
      child: CheckboxListTile(
        key: ValueKey<String>('scrape-row-${r.key}'),
        value: on,
        controlAffinity: ListTileControlAffinity.leading,
        onChanged: (bool? v) => _update(() {
          _picked = <String>{..._picked};
          if (v == true) {
            _picked.add(r.key);
          } else {
            _picked.remove(r.key);
          }
        }),
        title: Text(label, style: t.labelLarge),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: StashTokens.space1),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _labelled(l.scrapeNow, now, p),
              const SizedBox(height: StashTokens.space1),
              _labelled(l.scrapeScraped, next, p),
            ],
          ),
        ),
      ),
    );
  }

  Widget _labelled(String label, Widget value, StashPalette p) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 72),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelSmall
              ?.copyWith(color: p.textMuted),
        ),
      ),
      const SizedBox(width: StashTokens.space2),
      Expanded(child: value),
    ],
  );
}

/// Bottom bar of the compare step: what Apply does, and Apply.
class _ApplyBar extends StatelessWidget {
  const _ApplyBar({
    required this.label,
    required this.note,
    required this.onApply,
  });

  final String label;
  final String note;
  final VoidCallback? onApply;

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
                key: const ValueKey<String>('scrape-apply'),
                label: label,
                variant: StashButtonVariant.filled,
                onPressed: onApply,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
