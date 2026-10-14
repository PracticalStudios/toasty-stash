/// Settings > Feed & Reels (D50): the Feed's content type and
/// gallery grid, and Reels' loop and auto-advance. They are the same
/// stored values the Feed and Reels sheets change, per server:
/// * Feed: the saved engine state, through [forYouSettingsProvider] (the
///   running Feed gets the edit and applies it; otherwise it is written
///   into the saved state);
/// * Reels: while Reels runs, its controller (which stores the change);
///   otherwise the Reels store directly.
///
/// Cost: opening reads the Feed's saved state once (tens of KB) and the
/// Reels store (7 keys); each edit writes one of them.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/router/push_transition.dart';
import '../../../app/session/session_providers.dart';
import '../../../app/theme/tokens.dart';
import '../../../data/connection/stash_server.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/foundation/motion.dart';
import '../../feed/domain/feed_album_layout.dart'
    show feedGridSizes, resolvedGridSize;
import '../../feed/engine/feed_engine.dart';
import '../../foryou/state/foryou_settings.dart';
import '../../reels/data/reels_prefs_store.dart';
import '../../reels/domain/reels_intents.dart';
import '../../reels/domain/reels_prefs.dart';
import '../../reels/domain/reels_quick_filters.dart';
import '../../reels/ui/reels_providers.dart' show reelsRuntimeProvider;
import '../../reels/ui/reels_runtime.dart';
import '../catalog/settings_strings.dart';
import '../prefs/app_preferences.dart';
import '../state/settings_providers.dart';
import 'app_field_tile.dart';
import 'section_views.dart' show SettingsGroupCard;
import 'server_field_tile.dart' show ChoiceDialog;

class FeedReelsPanel extends ConsumerWidget {
  const FeedReelsPanel({super.key, required this.anchor});

  /// Key of a row, for jumps from search.
  final GlobalKey Function(String id) anchor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashServer? server = ref.watch(activeServerProvider);
    if (server == null) {
      return ListTile(
        key: const ValueKey<String>('settings-feed-reels-no-server'),
        leading: const Icon(Icons.dns_outlined),
        title: Text(l.settingsNoServerTitle),
        subtitle: Text(l.settingsNoServerBody),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _FeedGroup(anchor: anchor),
        // D109 M10 C: the gallery line, moved here from Data & storage.
        SettingsGroupCard(
          title: SettingsStrings.groupLabel(l, 'photoViewer'),
          children: <Widget>[
            KeyedSubtree(
              key: anchor('galleryLine'),
              child: AppFieldTile(def: AppPreferences.def('galleryLine')),
            ),
          ],
        ),
        _ReelsGroup(key: ValueKey<String>(server.id), anchor: anchor),
      ],
    );
  }
}

class _FeedGroup extends ConsumerStatefulWidget {
  const _FeedGroup({required this.anchor});
  final GlobalKey Function(String id) anchor;

  @override
  ConsumerState<_FeedGroup> createState() => _FeedGroupState();
}

class _FeedGroupState extends ConsumerState<_FeedGroup> {
  String _mode(AppLocalizations l, FeedFilterMode m) => switch (m) {
    FeedFilterMode.all => l.settingsFeedAll,
    FeedFilterMode.scenes => l.feedModeScenes,
    FeedFilterMode.galleries => l.feedModeGalleries,
  };

  void _apply(String id, Map<String, Object?> partial) {
    ref.read(focusedSettingProvider.notifier).set(id);
    ref.read(forYouSettingsProvider.notifier).apply(partial);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final ForYouSettingsView v = ref.watch(forYouSettingsProvider);
    final FeedSettings s = v.settings;
    final Color accent = Theme.of(context).colorScheme.primary;
    final bool ready = !v.loading;
    return SettingsGroupCard(
      title: SettingsStrings.groupLabel(l, 'feed'),
      children: <Widget>[
        KeyedSubtree(
          key: widget.anchor('feedContent'),
          child: ListTile(
            key: const ValueKey<String>('settings-feed-content'),
            enabled: ready,
            title: Text(SettingsStrings.fieldLabel(l, 'feedContent')),
            subtitle: Text(
              _mode(l, s.filterMode),
              style: TextStyle(color: accent),
            ),
            onTap: () async {
              final FeedFilterMode? m = await showDialog<FeedFilterMode>(
                context: context,
                builder: (BuildContext c) => ChoiceDialog<FeedFilterMode>(
                  title: SettingsStrings.fieldLabel(l, 'feedContent'),
                  options: <(FeedFilterMode, String)>[
                    for (final FeedFilterMode m in FeedFilterMode.values)
                      (m, _mode(l, m)),
                  ],
                  selected: s.filterMode,
                ),
              );
              if (m != null && m != s.filterMode) {
                _apply('feedContent', <String, Object?>{'filterMode': m.name});
              }
            },
          ),
        ),
        KeyedSubtree(
          key: widget.anchor('feedGridSize'),
          child: ListTile(
            key: const ValueKey<String>('settings-feed-grid'),
            enabled: ready,
            title: Text(SettingsStrings.fieldLabel(l, 'feedGridSize')),
            // D99 r1 P2-4: "By device" (6 on phones, 9 on tablets) or the
            // size picked.
            trailing: Text(
              feedGridSizes.contains(s.gridSize)
                  ? '${s.gridSize}'
                  : '${l.feedGridSizeByDevice} · '
                        '${resolvedGridSize(s.gridSize, MediaQuery.sizeOf(context))}',
              style: TextStyle(color: accent),
            ),
            onTap: () async {
              final int? g = await showDialog<int>(
                context: context,
                builder: (BuildContext c) => ChoiceDialog<int>(
                  title: SettingsStrings.fieldLabel(l, 'feedGridSize'),
                  options: <(int, String)>[
                    (0, l.feedGridSizeByDevice),
                    for (final int g in feedGridSizes) (g, '$g'),
                  ],
                  selected: feedGridSizes.contains(s.gridSize) ? s.gridSize : 0,
                ),
              );
              if (g != null && g != s.gridSize) {
                _apply('feedGridSize', <String, Object?>{'gridSize': g});
              }
            },
          ),
        ),
        // D74: an app-local choice, not part of the Feed's saved state.
        KeyedSubtree(
          key: widget.anchor('feedGalleryOpen'),
          child: AppFieldTile(def: AppPreferences.def('feedGalleryOpen')),
        ),
      ],
    );
  }
}

class _ReelsGroup extends ConsumerStatefulWidget {
  const _ReelsGroup({super.key, required this.anchor});
  final GlobalKey Function(String id) anchor;

  @override
  ConsumerState<_ReelsGroup> createState() => _ReelsGroupState();
}

class _ReelsGroupState extends ConsumerState<_ReelsGroup> {
  late final ReelsRuntime _runtime = ref.read(reelsRuntimeProvider);

  /// Stored values while Reels is not running; null until read.
  ReelsPrefs? _stored;

  /// The stored-values read; a write made before it ends waits for it, so
  /// it merges into the real stored prefs and never replaces them with
  /// defaults (the sort, saved filter, volume and picks stay).
  Future<void>? _loading;

  /// The quick-filter card's anchor: the jump target of the Filter
  /// window's "More filter settings" (D85.2 owner note).
  static const String _quickAnchor = 'reelsQuickFilters';

  /// The card flashes briefly when Reels sends the user here.
  bool _highlighted = false;
  Timer? _highlight;

  @override
  void initState() {
    super.initState();
    _runtime.addListener(_changed);
    _loading = _read();
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeHighlight());
  }

  @override
  void dispose() {
    _highlight?.cancel();
    _runtime.removeListener(_changed);
    _tick.dispose();
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  /// Opens the quick-filters page (and flashes its row) when a [settingsHighlightProvider]
  /// request names it (set by Reels before opening this section), then
  /// clears the request so a later visit does not flash again.
  void _maybeHighlight() {
    if (!mounted) return;
    final SettingsHighlightRequest? request = ref.read(
      settingsHighlightProvider,
    );
    if (request == null || request.id != _quickAnchor) return;
    ref.read(settingsHighlightProvider.notifier).consumed(request);
    // D109 Q6: the link from Reels lands on the quick-filters page itself.
    _openQuickPage();
    _highlight?.cancel();
    setState(() => _highlighted = true);
    _highlight = Timer(const Duration(milliseconds: 1500), () {
      if (mounted) setState(() => _highlighted = false);
    });
  }

  Future<void> _read() async {
    final ReelsPrefsStore? store = _runtime.store;
    ReelsPrefs prefs = const ReelsPrefs();
    try {
      if (store != null) prefs = ReelsPrefs.read(await store.read());
    } catch (_) {
      // Defaults (loop and auto-advance on). Only SharedPreferences itself
      // can throw here (ReelsPrefs.read tolerates bad values), and then a
      // later write normally fails too; ReelsRuntime.start falls back the
      // same way.
    }
    if (mounted) setState(() => _stored = prefs);
  }

  (bool, bool, bool)? get _values {
    if (_runtime.started) {
      return (
        _runtime.state.loop,
        _runtime.state.autoAdvance,
        _runtime.state.fillScreen,
      );
    }
    final ReelsPrefs? s = _stored;
    return s == null ? null : (s.loop, s.autoAdvance, s.fillScreen);
  }

  Future<void> _set(String id, String key, bool on) async {
    ref.read(focusedSettingProvider.notifier).set(id);
    if (!_runtime.started && _stored == null) await _loading;
    if (!mounted) return;
    if (_runtime.started) {
      final (bool loop, bool auto, bool fill) = _values!;
      if (key == ReelsPrefs.keyLoop && loop != on) {
        _runtime.dispatch(const ReelsToggleLoop());
      } else if (key == ReelsPrefs.keyAutoAdvance && auto != on) {
        _runtime.dispatch(const ReelsToggleAutoAdvance());
      } else if (key == ReelsPrefs.keyFillScreen && fill != on) {
        _runtime.dispatch(const ReelsToggleFillScreen());
      }
      return;
    }
    final ReelsPrefs s = _stored ?? const ReelsPrefs();
    final ReelsPrefs next = s.copyWith(
      loop: key == ReelsPrefs.keyLoop ? on : s.loop,
      autoAdvance: key == ReelsPrefs.keyAutoAdvance ? on : s.autoAdvance,
      fillScreen: key == ReelsPrefs.keyFillScreen ? on : s.fillScreen,
    );
    setState(() => _stored = next);
    try {
      await _runtime.store?.writeFlag(key, on);
    } catch (_) {
      // Shown for this session; Reels reads the store again next start.
    }
  }

  // --------------------------------------------------- quick filters (D85.2)

  /// The quick-filter settings: while Reels runs its controller owns
  /// them; otherwise the stored copy is shown.
  ReelsQuickFilterSettings get _quickSettings =>
      (_runtime.started
          ? _runtime.state.quickSettings
          : _stored?.quickSettings) ??
      const ReelsQuickFilterSettings();

  /// Row id of a quick toggle's visibility switch or default-on switch.
  static String quickRowId(String prefix, ReelsQuickFilter f) =>
      'reels$prefix${f.name[0].toUpperCase()}${f.name.substring(1)}';

  /// Row name of a quick toggle (settings lists; the Filter window's
  /// chips add the threshold or window).
  static String quickRowName(AppLocalizations l, ReelsQuickFilter f) =>
      switch (f) {
        ReelsQuickFilter.portrait => l.reelsQuickPortrait,
        ReelsQuickFilter.short => l.reelsQuickShortName,
        ReelsQuickFilter.unwatched => l.reelsQuickUnwatched,
        ReelsQuickFilter.favorites => l.reelsQuickFavorites,
        ReelsQuickFilter.recent => l.reelsQuickRecentName,
      };

  static Set<ReelsQuickFilter> _toggled(
    Set<ReelsQuickFilter> set,
    ReelsQuickFilter f, {
    required bool on,
  }) => on
      ? (<ReelsQuickFilter>{...set}..add(f))
      : (<ReelsQuickFilter>{...set}..remove(f));

  Future<void> _setQuick(
    String id,
    ReelsQuickFilterSettings Function(ReelsQuickFilterSettings) change,
  ) async {
    ref.read(focusedSettingProvider.notifier).set(id);
    if (!_runtime.started && _stored == null) await _loading;
    if (!mounted) return;
    final ReelsQuickFilterSettings next = change(_quickSettings);
    if (_runtime.started) {
      _runtime.dispatch(ReelsQuickFilterSettingsChanged(next));
      return;
    }
    final ReelsPrefs s = _stored ?? const ReelsPrefs();
    final ReelsPrefs updated = s.copyWith(quickSettings: next);
    setState(() => _stored = updated);
    try {
      await _runtime.store?.write(updated);
    } catch (_) {
      // Shown for this session; Reels reads the store again next start.
    }
  }

  Future<void> _pickShortSeconds(int current) async {
    final AppLocalizations l = AppLocalizations.of(context);
    final int? picked = await showDialog<int>(
      context: context,
      builder: (BuildContext c) => ChoiceDialog<int>(
        title: l.reelsQuickShortUnder,
        options: <(int, String)>[
          for (final int s in ReelsQuickFilterSettings.shortChoices)
            (s, l.reelsSettingsSeconds('$s')),
        ],
        selected: current,
      ),
    );
    if (picked != null && picked != current) {
      await _setQuick(
        'reelsShortSeconds',
        (ReelsQuickFilterSettings s) => s.copyWith(shortSeconds: picked),
      );
    }
  }

  Future<void> _pickRecentDays(int current) async {
    final AppLocalizations l = AppLocalizations.of(context);
    final int? picked = await showDialog<int>(
      context: context,
      builder: (BuildContext c) => ChoiceDialog<int>(
        title: l.reelsQuickRecentWithin,
        options: <(int, String)>[
          for (final int d in ReelsQuickFilterSettings.recentChoices)
            (d, l.reelsSettingsDays('$d')),
        ],
        selected: current,
      ),
    );
    if (picked != null && picked != current) {
      await _setQuick(
        'reelsRecentDays',
        (ReelsQuickFilterSettings s) => s.copyWith(recentDays: picked),
      );
    }
  }

  /// The sub-page (D109 Q6): "Quick filters in Reels" (which chips show,
  /// the two thresholds) and "On by default". It repaints when the
  /// settings change (from a switch here, or from Reels while it runs).
  void _openQuickPage() {
    final AppLocalizations l = AppLocalizations.of(context);
    unawaited(
      Navigator.of(context).push<void>(
        StashPushRoute<void>(
          context: context,
          builder: (BuildContext c) => Scaffold(
            key: const ValueKey<String>('settings-reels-quick-page'),
            appBar: AppBar(title: Text(l.settingsReelsQuickFilters)),
            body: ValueListenableBuilder<int>(
              valueListenable: _tick,
              builder: (BuildContext c, int _, Widget? _) =>
                  ListView(children: <Widget>[_quickCards(c)]),
            ),
          ),
        ),
      ),
    );
  }

  Widget _quickCards(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final ReelsQuickFilterSettings quick = _quickSettings;
    final Color accent = Theme.of(context).colorScheme.primary;
    final Widget quickCard = SettingsGroupCard(
      title: l.reelsQuickSettingsTitle,
      children: <Widget>[
        for (final ReelsQuickFilter f in ReelsQuickFilter.values)
          SwitchListTile(
            key: ValueKey<String>('settings-${quickRowId('Show', f)}'),
            title: Text(quickRowName(l, f)),
            value: quick.shows(f),
            onChanged: (bool on) async {
              await _setQuick(
                quickRowId('Show', f),
                (ReelsQuickFilterSettings s) =>
                    s.copyWith(hidden: _toggled(s.hidden, f, on: !on)),
              );
            },
          ),
        ListTile(
          key: const ValueKey<String>('settings-reelsShortSeconds'),
          title: Text(l.reelsQuickShortUnder),
          trailing: Text(
            l.reelsSettingsSeconds('${quick.shortSeconds}'),
            style: TextStyle(color: accent),
          ),
          onTap: () => unawaited(_pickShortSeconds(quick.shortSeconds)),
        ),
        ListTile(
          key: const ValueKey<String>('settings-reelsRecentDays'),
          title: Text(l.reelsQuickRecentWithin),
          trailing: Text(
            l.reelsSettingsDays('${quick.recentDays}'),
            style: TextStyle(color: accent),
          ),
          onTap: () => unawaited(_pickRecentDays(quick.recentDays)),
        ),
      ],
    );
    final Widget defaultsCard = SettingsGroupCard(
      title: l.reelsQuickDefaultsTitle,
      children: <Widget>[
        for (final ReelsQuickFilter f in ReelsQuickFilter.values)
          SwitchListTile(
            key: ValueKey<String>('settings-${quickRowId('Default', f)}'),
            title: Text(quickRowName(l, f)),
            value: quick.defaultOn.contains(f),
            onChanged: (bool on) => _setQuick(
              quickRowId('Default', f),
              (ReelsQuickFilterSettings s) =>
                  s.copyWith(defaultOn: _toggled(s.defaultOn, f, on: on)),
            ),
          ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[quickCard, defaultsCard],
    );
  }

  /// Bumped with every setState: the open sub-page repaints from it.
  final ValueNotifier<int> _tick = ValueNotifier<int>(0);

  @override
  void setState(VoidCallback fn) {
    super.setState(fn);
    _tick.value++;
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final (bool, bool, bool)? v = _values;
    final Color accent = Theme.of(context).colorScheme.primary;
    ref.listen<SettingsHighlightRequest?>(settingsHighlightProvider, (_, _) {
      _maybeHighlight();
    });
    Widget row(String id, String key, bool? value, {bool defaultOn = true}) =>
        KeyedSubtree(
          key: widget.anchor(id),
          child: SwitchListTile(
            key: ValueKey<String>('settings-$id'),
            title: Text(SettingsStrings.fieldLabel(l, id)),
            value: value ?? defaultOn,
            onChanged: value == null ? null : (bool on) => _set(id, key, on),
          ),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SettingsGroupCard(
          title: SettingsStrings.groupLabel(l, 'reels'),
          children: <Widget>[
            row('reelsLoop', ReelsPrefs.keyLoop, v?.$1),
            // D90 2b: the Settings row of the "Fill the screen" toggle,
            // after Loop (mock). Off by default (fitted, not edge to
            // edge).
            row(
              'reelsFillScreen',
              ReelsPrefs.keyFillScreen,
              v?.$3,
              defaultOn: false,
            ),
            row('reelsAutoAdvance', ReelsPrefs.keyAutoAdvance, v?.$2),
          ],
        ),
        // D109 Q6: the quick-filter switches and thresholds (12 rows) sit
        // on their own page, opened from this one row.
        KeyedSubtree(
          key: widget.anchor(_quickAnchor),
          child: AnimatedContainer(
            key: const ValueKey<String>('reels-quick-filters-flash'),
            duration: StashMotion.of(
              context,
              const Duration(milliseconds: 240),
            ),
            decoration: BoxDecoration(
              color: _highlighted
                  ? accent.withValues(alpha: 0.18)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(StashTokens.radiusLg),
            ),
            child: SettingsGroupCard(
              title: null,
              children: <Widget>[
                ListTile(
                  key: const ValueKey<String>('settings-reels-quick-filters'),
                  title: Text(l.settingsReelsQuickFilters),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: _openQuickPage,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
