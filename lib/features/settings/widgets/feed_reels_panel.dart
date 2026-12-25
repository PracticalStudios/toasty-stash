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

import '../../../app/session/session_providers.dart';
import '../../../app/theme/app_theme.dart';
import '../../../data/connection/stash_server.dart';
import '../../../l10n/app_localizations.dart';
import '../../feed/domain/feed_album_layout.dart'
    show feedGridSizes, resolvedGridSize;
import '../../feed/engine/feed_engine.dart';
import '../../foryou/state/foryou_settings.dart';
import '../../reels/data/reels_prefs_store.dart';
import '../../reels/domain/reels_intents.dart';
import '../../reels/domain/reels_prefs.dart';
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
    final Color accent = StashPalette.of(context).accentText;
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
            // The size in use: the one picked, or the device default.
            trailing: Text(
              '${resolvedGridSize(s.gridSize, MediaQuery.sizeOf(context))}',
              style: TextStyle(color: accent),
            ),
            onTap: () async {
              final int? g = await showDialog<int>(
                context: context,
                builder: (BuildContext c) => ChoiceDialog<int>(
                  title: SettingsStrings.fieldLabel(l, 'feedGridSize'),
                  options: <(int, String)>[
                    for (final int g in feedGridSizes) (g, '$g'),
                  ],
                  selected: resolvedGridSize(
                    s.gridSize,
                    MediaQuery.sizeOf(context),
                  ),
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

  @override
  void initState() {
    super.initState();
    _runtime.addListener(_changed);
    _loading = _read();
  }

  @override
  void dispose() {
    _runtime.removeListener(_changed);
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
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

  (bool, bool, bool, bool)? get _values {
    if (_runtime.started) {
      return (
        _runtime.state.loop,
        _runtime.state.autoAdvance,
        _runtime.state.fillScreen,
        _runtime.state.hideControls,
      );
    }
    final ReelsPrefs? s = _stored;
    return s == null
        ? null
        : (s.loop, s.autoAdvance, s.fillScreen, s.hideControls);
  }

  Future<void> _set(String id, String key, bool on) async {
    ref.read(focusedSettingProvider.notifier).set(id);
    if (!_runtime.started && _stored == null) await _loading;
    if (!mounted) return;
    if (_runtime.started) {
      final (bool loop, bool auto, bool fill, bool hide) = _values!;
      if (key == ReelsPrefs.keyLoop && loop != on) {
        _runtime.dispatch(const ReelsToggleLoop());
      } else if (key == ReelsPrefs.keyAutoAdvance && auto != on) {
        _runtime.dispatch(const ReelsToggleAutoAdvance());
      } else if (key == ReelsPrefs.keyFillScreen && fill != on) {
        _runtime.dispatch(const ReelsToggleFillScreen());
      } else if (key == ReelsPrefs.keyHideControls && hide != on) {
        _runtime.dispatch(const ReelsToggleHideControls());
      }
      return;
    }
    final ReelsPrefs s = _stored ?? const ReelsPrefs();
    final ReelsPrefs next = s.copyWith(
      loop: key == ReelsPrefs.keyLoop ? on : s.loop,
      autoAdvance: key == ReelsPrefs.keyAutoAdvance ? on : s.autoAdvance,
      fillScreen: key == ReelsPrefs.keyFillScreen ? on : s.fillScreen,
      hideControls: key == ReelsPrefs.keyHideControls ? on : s.hideControls,
    );
    setState(() => _stored = next);
    try {
      await _runtime.store?.writeFlag(key, on);
    } catch (_) {
      // Shown for this session; Reels reads the store again next start.
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final (bool, bool, bool, bool)? v = _values;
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
            // D263: on by default.
            row('reelsHideControls', ReelsPrefs.keyHideControls, v?.$4),
            row('reelsAutoAdvance', ReelsPrefs.keyAutoAdvance, v?.$2),
          ],
        ),
      ],
    );
  }
}
