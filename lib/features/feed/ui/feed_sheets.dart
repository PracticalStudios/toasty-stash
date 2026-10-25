/// The Feed settings sheet (FEED-PORT-SPEC §15 settings panel,
/// `AO:src/features/settings/SettingsPanel.tsx:18-188`) and the filter
/// sheet (the Browse criteria panel for scenes and galleries).
///
/// Settings are edited as a draft and applied when the sheet closes, so
/// each choice applies together when the sheet closes.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/result.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../browse/domain/object_filter.dart';
import '../../browse/model/browse_kind.dart';
import '../../browse/ui/browse_sheet.dart';
import '../../browse/ui/browse_sheets.dart' show showSavedFiltersSheetFor;
import '../../browse/ui/filter_panel.dart';
import '../../foryou/ui/foryou_settings_panel.dart';
import '../../settings/catalog/setting_definitions.dart' show SettingsSectionId;
import '../../settings/settings_routes.dart';
import '../domain/feed_album_layout.dart';
import '../domain/feed_items.dart';
import '../engine/feed_engine.dart';
import '../index/feed_index_sync.dart';
import '../state/feed_controller.dart';
import '../state/feed_view_state.dart';
import 'feed_saved_filters.dart';

// ---------------------------------------------------------------- settings

/// Opens the settings sheet; the edited values are applied on close.
///
/// O-F22: the ranking knobs (discover / familiar, mix, advanced weights,
/// show hidden, reset all) are the app-wide "For you" settings now; this
/// sheet keeps the Feed-only items (grid size, the index) and a
/// shortcut that opens the same "For you" settings as Settings > For you.
Future<void> showFeedSettingsSheet(BuildContext context, WidgetRef ref) async {
  final AppLocalizations l = AppLocalizations.of(context);
  final Map<String, Object?> draft = <String, Object?>{};
  final FeedController ctl = ref.read(feedControllerProvider.notifier);
  // The toolbar may rebuild under the sheet; the navigator stays.
  final NavigatorState nav = Navigator.of(context);
  bool forYou = false;
  bool moreSettings = false;
  await showBrowseSheet<void>(
    context,
    title: l.feedSettingsTitle,
    tall: true,
    body: (BuildContext sheet) => FeedSettingsBody(
      draft: draft,
      onForYou: () {
        forYou = true;
        Navigator.of(sheet).pop();
      },
      // D89.2 (option B): the way out to the full Feed & Reels settings.
      onMoreSettings: () {
        moreSettings = true;
        Navigator.of(sheet).pop();
      },
    ),
  );
  if (draft.isNotEmpty) ctl.applySettings(draft);
  if (moreSettings && nav.mounted) {
    SettingsRoutes.open(nav.context, SettingsSectionId.feedReels);
  }
  if (forYou && nav.mounted) await showForYouSettingsSheet(nav.context);
}

class FeedSettingsBody extends ConsumerStatefulWidget {
  const FeedSettingsBody({
    super.key,
    required this.draft,
    this.onForYou,
    this.onMoreSettings,
  });

  /// Changed settings (keys of the saved settings JSON).
  final Map<String, Object?> draft;

  /// Opens the "For you" settings (the sheet closes first).
  final VoidCallback? onForYou;

  /// Opens the full Feed & Reels settings (D89.2; the sheet closes first).
  final VoidCallback? onMoreSettings;

  static const Key forYouKey = ValueKey<String>('feed-foryou-settings');
  static const Key moreSettingsKey = ValueKey<String>('feed-more-settings');

  @override
  ConsumerState<FeedSettingsBody> createState() => _FeedSettingsBodyState();
}

class _FeedSettingsBodyState extends ConsumerState<FeedSettingsBody> {
  Map<String, Object?> get _d => widget.draft;

  double _num(FeedSettings s, String key) {
    final Object? v = _d.containsKey(key) ? _d[key] : s.toJson()[key];
    return v is num ? v.toDouble() : 0;
  }

  Widget _heading(String text) => Padding(
    padding: const EdgeInsetsDirectional.fromSTEB(
      StashTokens.space4,
      StashTokens.sectionHeadingTop,
      StashTokens.space4,
      StashTokens.sectionHeadingBottom,
    ),
    child: Semantics(
      header: true,
      child: Text(text, style: Theme.of(context).textTheme.titleSmall),
    ),
  );

  Future<void> _verify() async {
    final AppLocalizations l = AppLocalizations.of(context);
    final Result<FeedVerifyResult> r = await ref
        .read(feedControllerProvider.notifier)
        .verifyIndex();
    if (!mounted) return;
    showStashToast(
      context,
      message: switch (r) {
        Ok<FeedVerifyResult>(:final FeedVerifyResult value) => l.feedVerifyDone(
          value.extrasPruned,
          value.missingAdded,
        ),
        Err<FeedVerifyResult>() => l.feedVerifyFailed,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final FeedViewState st = ref.watch(feedControllerProvider);
    final FeedSettings s = st.settings;
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          // O-F22: the shortcut to the shared "For you" settings.
          ListTile(
            key: FeedSettingsBody.forYouKey,
            leading: const Icon(Icons.auto_awesome_outlined),
            title: Text(l.forYouSettingsShortcut),
            subtitle: Text(l.forYouSettingsShortcutDesc),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: widget.onForYou,
          ),
          _heading(l.feedSettingsPlayback),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: StashTokens.space4,
              vertical: StashTokens.space2,
            ),
            child: Row(
              children: <Widget>[
                Expanded(child: Text(l.feedGridSizeLabel)),
                StashSegmented<int>(
                  key: const ValueKey<String>('feed-grid-size'),
                  segments: <StashSegment<int>>[
                    for (final int g in feedGridSizes)
                      StashSegment<int>(
                        value: g,
                        label: '$g',
                        semanticLabel: l.feedGridSize(g),
                      ),
                  ],
                  selected: resolvedGridSize(
                    _num(s, 'gridSize').round(),
                    MediaQuery.sizeOf(context),
                  ),
                  onChanged: (int g) => setState(() => _d['gridSize'] = g),
                ),
              ],
            ),
          ),
          _heading(l.feedSettingsIndex),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              StashTokens.space4,
              StashTokens.space2,
              StashTokens.space4,
              StashTokens.space4,
            ),
            child: StashButton(
              key: const ValueKey<String>('feed-verify'),
              label: l.feedVerifyIndex,
              icon: Icons.fact_check_outlined,
              loading: st.verifying,
              loadingSemanticLabel: l.feedVerifying,
              expand: true,
              variant: StashButtonVariant.outline,
              onPressed: st.verifying ? null : () => unawaited(_verify()),
            ),
          ),
          // D89.2 (option B): the way out to the full Feed & Reels
          // settings, at the bottom of the sheet.
          ListTile(
            key: FeedSettingsBody.moreSettingsKey,
            leading: const Icon(Icons.settings_outlined),
            title: Text(l.feedMoreSettings),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: widget.onMoreSettings,
          ),
        ],
      ),
    );
  }
}

// ----------------------------------------------------------------- filters

/// The filter sheet: criteria for scenes and for galleries (per the
/// mode), applied with Apply; Clear all removes every criterion.
Future<void> showFeedFilterSheet(BuildContext context, WidgetRef ref) {
  final AppLocalizations l = AppLocalizations.of(context);
  final FeedViewState st = ref.read(feedControllerProvider);
  final ValueNotifier<FeedFilters> draft = ValueNotifier<FeedFilters>(
    st.filters,
  );
  final FeedController ctl = ref.read(feedControllerProvider.notifier);
  return showBrowseSheet<void>(
    context,
    title: l.feedFilterTitle,
    tall: true,
    bodyFlows: true,
    body: (BuildContext sheet) =>
        _FilterBody(draft: draft, mode: st.settings.filterMode),
    // Two even halves as before; a short window (under 480 dp tall) puts
    // the footer in a sideways scroll with no width to share, so there the
    // buttons sit at their own width (Expanded would throw).
    footer: (BuildContext sheet) => LayoutBuilder(
      builder: (BuildContext _, BoxConstraints box) => Row(
        mainAxisSize: box.hasBoundedWidth ? MainAxisSize.max : MainAxisSize.min,
        children: <Widget>[
          Flexible(
            fit: box.hasBoundedWidth ? FlexFit.tight : FlexFit.loose,
            child: StashButton(
              key: const ValueKey<String>('feed-filter-clear'),
              label: l.feedClearFilters,
              variant: StashButtonVariant.text,
              onPressed: () {
                Navigator.of(sheet).pop();
                ref.read(feedSavedPicksProvider.notifier).clear();
                ctl.setFilters(FeedFilters());
              },
            ),
          ),
          const SizedBox(width: StashTokens.space2),
          Flexible(
            fit: box.hasBoundedWidth ? FlexFit.tight : FlexFit.loose,
            child: StashButton(
              key: const ValueKey<String>('feed-filter-apply'),
              label: l.feedApplyFilters,
              variant: StashButtonVariant.filled,
              onPressed: () {
                Navigator.of(sheet).pop();
                ctl.setFilters(draft.value);
              },
            ),
          ),
        ],
      ),
    ),
  ).whenComplete(draft.dispose);
}

class _FilterBody extends ConsumerStatefulWidget {
  const _FilterBody({required this.draft, required this.mode});

  final ValueNotifier<FeedFilters> draft;
  final FeedFilterMode mode;

  @override
  ConsumerState<_FilterBody> createState() => _FilterBodyState();
}

class _FilterBodyState extends ConsumerState<_FilterBody> {
  late BrowseKind _kind = widget.mode == FeedFilterMode.galleries
      ? BrowseKind.gallery
      : BrowseKind.scene;

  // D109 M7: the Feed's search lives in this window.
  late final TextEditingController _search = TextEditingController(
    text: widget.draft.value.search,
  );

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    return ValueListenableBuilder<FeedFilters>(
      valueListenable: widget.draft,
      builder: (BuildContext context, FeedFilters f, Widget? _) {
        final bool scenes = _kind == BrowseKind.scene;
        final ObjectFilter criteria = scenes ? f.scenes : f.galleries;
        // D161: the chip carries the name of the saved filter these
        // criteria still equal.
        final FeedSavedPick? pick = activeFeedPick(
          ref.watch(feedSavedPicksProvider),
          _kind,
          criteria,
          f.chipOf(scenesType: scenes),
        );
        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  StashTokens.space4,
                  StashTokens.space2,
                  StashTokens.space4,
                  StashTokens.space2,
                ),
                child: TextField(
                  key: const ValueKey<String>('feed-filter-search'),
                  controller: _search,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: l.feedSearchHint,
                    prefixIcon: const Icon(Icons.search_rounded),
                    isDense: true,
                  ),
                  // D255: typing removes the search chip of every type
                  // the box searches, for good (one search per request).
                  onChanged: (String v) => widget.draft.value = widget
                      .draft
                      .value
                      .copyWith(search: v)
                      .withoutChips(
                        ofScenes: widget.mode != FeedFilterMode.galleries,
                        ofGalleries: widget.mode != FeedFilterMode.scenes,
                      ),
                ),
              ),
              if (widget.mode == FeedFilterMode.all)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: StashTokens.space4,
                    vertical: StashTokens.space2,
                  ),
                  // D252: the outline hugs the two buttons, not the row.
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: StashSegmented<BrowseKind>(
                      key: const ValueKey<String>('feed-filter-kind'),
                      segments: <StashSegment<BrowseKind>>[
                        StashSegment<BrowseKind>(
                          value: BrowseKind.scene,
                          label: l.feedModeScenes,
                        ),
                        StashSegment<BrowseKind>(
                          value: BrowseKind.gallery,
                          label: l.feedModeGalleries,
                        ),
                      ],
                      selected: _kind,
                      onChanged: (BrowseKind k) => setState(() => _kind = k),
                    ),
                  ),
                ),
              BrowseFilterPanel(
                key: ValueKey<BrowseKind>(_kind),
                kind: _kind,
                filter: criteria,
                savedName: pick?.name,
                searchChip: f.chipOf(scenesType: scenes),
                onSearchRemoved: () => widget.draft.value = widget.draft.value
                    .withChip(scenesType: scenes),
                onSaved: () => showSavedFiltersSheetFor(
                  context,
                  FeedSavedHost(
                    kind: _kind,
                    draft: widget.draft,
                    container: ProviderScope.containerOf(context),
                  ),
                ),
                onChanged: (ObjectFilter next) => widget.draft.value = scenes
                    ? f.copyWith(scenes: next)
                    : f.copyWith(galleries: next),
              ),
            ],
          ),
        );
      },
    );
  }
}
