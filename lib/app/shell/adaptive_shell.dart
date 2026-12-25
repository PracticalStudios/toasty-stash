import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/result.dart';
import '../../data/connection/stash_server.dart';
import '../../features/connection/auth_recovery.dart';
import '../../features/connection/connection_routes.dart';
import '../../features/connection/server_chooser.dart';
import '../../features/connection/setup/setup_messages.dart'
    show unreadableVersionText;
import '../../data/connection/server_address.dart' show kMinimumStashVersion;
import '../../features/admin/ui/task_outcome_toasts.dart';
import '../../features/browse/ui/library_count_widgets.dart'
    show LibraryCountsTriggers;
import '../../features/browse/state/browse_tab_entry.dart'
    show browseTabEntryProvider;
import '../../features/home/state/home_retap.dart' show homeRetapProvider;
import '../../features/player/mini/mini_player_dock.dart';
import '../../features/settings/prefs/app_preferences.dart';
import '../router/app_router.dart'
    show
        browseBranchIndex,
        feedBranchIndex,
        homeBranchIndex,
        reelsBranchIndex,
        settingsBranchIndex;
import '../router/nav_intents.dart';
import '../session/migration_watch.dart';
import '../session/session_providers.dart';
import '../session/too_old_dismissal.dart';
import '../session/version_watch.dart';
import '../theme/app_theme.dart' show StashTabBarTokens;
import '../theme/tokens.dart';

import '../../l10n/app_localizations.dart';
import '../../ui/ui.dart';
import 'auto_hide_bars.dart';
import 'back_ladder.dart';
import 'champ_tab_bar.dart';
import 'top_strips.dart';
import 'display_refresh.dart';
import 'server_switch_crossfade.dart';

/// One of the five locked destinations (D2) with its glyph and labels.
class _Destination {
  const _Destination(this.glyph, this.label, this.tooltip);
  final ChampNavGlyph glyph;
  final String label;
  final String tooltip;
}

List<_Destination> _destinations(AppLocalizations l) => <_Destination>[
  _Destination(ChampNavGlyph.home, l.navHome, l.navHomeTooltip),
  _Destination(ChampNavGlyph.reels, l.navReels, l.navReelsTooltip),
  _Destination(ChampNavGlyph.feed, l.navFeed, l.navFeedTooltip),
  _Destination(ChampNavGlyph.browse, l.navBrowse, l.navBrowseTooltip),
  _Destination(ChampNavGlyph.settings, l.navSettings, l.navSettingsTooltip),
];

/// App shell (D2, D29, INFORMATION-ARCHITECTURE §1).
///
/// Every width, tablets included, uses the same five-item bottom bar
/// (O-F5: 56 dp + the system inset); there is no side rail (D29). The
/// server chooser's visible entry is the avatar in the Settings header
/// (ServerChooserButton); a long-press on the Settings tab opens it too.
/// Resizing never moves the [navigationShell] in the tree (keyed body
/// slot), so no destination stack, scroll position, or draft is
/// recreated.
///
/// Every scrolling screen makes the bar auto-hide (D39, with the D33 /
/// D36.1 values) through [AutoHideBarsRegion]: Home, Feed and Reels, the
/// Browse hub, lists and wall, the detail pages, Settings (with jobs and
/// logs). While one of them is on top the body extends under the bar and
/// the bar slides and fades with the shared [ShellBarsController]. The bar
/// stays for screen readers and on screens with nothing to scroll.
class AdaptiveShell extends ConsumerStatefulWidget {
  const AdaptiveShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const Key bodyKey = ValueKey<String>('adaptive-shell-body');
  static const Key barKey = ValueKey<String>('adaptive-shell-bar');
  static const Key authBannerKey = ValueKey<String>('adaptive-shell-auth');
  static const Key migrationBannerKey = ValueKey<String>(
    'adaptive-shell-migration',
  );
  static const Key versionBannerKey = ValueKey<String>(
    'adaptive-shell-version',
  );

  @override
  ConsumerState<AdaptiveShell> createState() => _AdaptiveShellState();
}

class _AdaptiveShellState extends ConsumerState<AdaptiveShell>
    with SingleTickerProviderStateMixin {
  late final ShellBarsController _bars = ShellBarsController(vsync: this)
    ..addListener(_barsChanged);

  StatefulNavigationShell get navigationShell => widget.navigationShell;

  /// Id of the server the destination stacks belong to ('' = none yet).
  String? _stacksFor;

  /// A server switch starts every destination's stack over (D48): for one
  /// frame the stacks are taken out of the tree, so their state and their
  /// restoration data are gone, then they come back empty at Home's root
  /// (the switch opens `/home`). Nothing of the old server stays behind a
  /// tab or under back. Returns whether the stacks are out this frame.
  bool _stacksReset(StashServer? server) {
    final String id = server?.id ?? '';
    final String? was = _stacksFor;
    if (was == null) {
      _stacksFor = id;
      return false;
    }
    if (was == id) return false;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _stacksFor = id);
    });
    return true;
  }

  @override
  void initState() {
    super.initState();
    // D36.7: the display's highest refresh rate (Android asks at launch
    // too; this repeats it once the app is up).
    unawaited(const DisplayRefresh().requestHighest());
  }

  @override
  void dispose() {
    _bars
      ..removeListener(_barsChanged)
      ..dispose();
    super.dispose();
  }

  /// Auto-hide turned on or off (a screen came on top or left).
  void _barsChanged() {
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() {});
      });
    } else if (mounted) {
      setState(() {});
    }
  }

  void _select(WidgetRef ref, int index) {
    // A destination switch drops forward intents queued for the old stack
    // (INTERACTION-MOTION-SPEC §2).
    ref.read(navIntentsProvider).clearPending();
    // Re-selecting the active destination returns it to its root, like
    // the platform navigation bars do; other destinations keep their stack.
    final bool reselected = index == navigationShell.currentIndex;
    navigationShell.goBranch(index, initialLocation: reselected);
    // D73: re-tapping Home also jumps its list to the top, at once (no
    // animation, no reload). Other tabs are unchanged.
    if (reselected && index == homeBranchIndex) {
      ref.read(homeRetapProvider).retap();
    }
    // D154: entering the Browse tab from another tab reshuffles a random
    // list on top (a re-tap pops to the hub instead, so it is excluded).
    if (!reselected && index == browseBranchIndex) {
      ref.read(browseTabEntryProvider).entered();
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final List<_Destination> items = _destinations(l);
    final int index = navigationShell.currentIndex;
    final StashServer? server = ref.watch(activeServerProvider);
    final bool resetting = _stacksReset(server);
    final Failure? authFailure = ref.watch(authRecoveryProvider);
    final bool migration = server != null && ref.watch(migrationNeededProvider);
    final UnsupportedServerVersion? watched = server == null
        ? null
        : ref.watch(serverVersionWatchProvider);
    // A too-old notice the user dismissed stays hidden for that server and
    // version (and while the stored choice is still being read).
    final TooOldDismissal dismissal = ref.watch(tooOldDismissalProvider);
    final UnsupportedServerVersion? unsupported =
        watched != null &&
            watched.tooOld &&
            (!dismissal.loaded || dismissal.hides(watched.version))
        ? null
        : watched;
    final double barExtent =
        StashTabBarTokens.height + MediaQuery.paddingOf(context).bottom;
    _bars
      ..travel = barExtent
      ..reduced = StashMotion.reduced(context);
    final bool autoHide = _bars.active;

    final Widget bar = ChampTabBar(
      key: AdaptiveShell.barKey,
      toastIcons: ref.watch(appPreferencesProvider.select((p) => p.toastIcons)),
      selectedIndex: index,
      onSelected: (int i) => _select(ref, i),
      tabs: <ChampTab>[
        for (int i = 0; i < items.length; i++)
          ChampTab(
            glyph: items[i].glyph,
            label: items[i].label,
            tooltip: items[i].tooltip,
            // A long press on Settings opens the server chooser (O-F6),
            // besides the avatar in the Settings header.
            onLongPress: i == settingsBranchIndex && server != null
                ? () => showServerChooser(context)
                : null,
            longPressHint: i == settingsBranchIndex && server != null
                ? l.chooserSwitchTooltip
                : null,
          ),
      ],
    );

    return ShellBars(
      controller: _bars,
      barExtent: barExtent,
      active: autoHide,
      // System back unwinds one visible step at a time and leaves the app
      // only from Home at rest (D47).
      child: ShellBackLadder(
        navigationShell: navigationShell,
        bars: _bars,
        // The mini player (D52.8) over the page, above the bottom bar;
        // Feed and Reels close it.
        child: MiniPlayerDock(
          mediaTab: index == reelsBranchIndex || index == feedBranchIndex,
          // D94.7: a toast when a task this phone started has ended.
          child: TaskOutcomeToasts(
            child: LibraryCountsTriggers(
              child: Scaffold(
                // Home / Feed / Reels on top: the content runs under the bar,
                // which hides.
                extendBody: autoHide,
                // The keyboard sits over the bottom bar rather than lifting it:
                // the bar keeps its place behind the keys and the page's own
                // Scaffold takes the keyboard inset, so content reaches the keys
                // (review r1 #9; the old way left a 56 dp strip above them).
                resizeToAvoidBottomInset: false,
                // The body's own context: its padding includes the bar when the
                // body runs under it.
                body: Builder(
                  builder: (BuildContext body) => ShellTopStrips(
                    key: AdaptiveShell.bodyKey,
                    // D91 P3: each strip grows in and shrinks away, the page
                    // slides with it.
                    auth: authFailure != null
                        ? _AuthBanner(
                            proxy: authFailure is ProxyFailure,
                            certificate:
                                authFailure is CertificateChangedFailure,
                            blocked: authFailure is StashBlockedFailure
                                ? authFailure
                                : null,
                          )
                        : null,
                    version: unsupported != null
                        ? _VersionBanner(unsupported: unsupported)
                        : null,
                    migration: migration
                        ? _MigrationBanner(server: server)
                        : null,
                    page: (bool topStrip) => MediaQuery.removePadding(
                      context: body,
                      removeTop: topStrip,
                      child: MiniPlayerInset(
                        child: ServerSwitchCrossfade(
                          serverId: server?.id ?? '',
                          resetting: resetting,
                          child: navigationShell,
                        ),
                      ),
                    ),
                  ),
                ),
                bottomNavigationBar: ShellBarsSlide(fade: true, child: bar),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The active server rejected the saved sign-in mid-session (E13): a
/// strip with the one recovery, "Edit server".
class _AuthBanner extends ConsumerStatefulWidget {
  const _AuthBanner({
    this.proxy = false,
    this.certificate = false,
    this.blocked,
  });

  /// A reverse proxy refused, not Stash (D115).
  final bool proxy;

  /// The server's certificate changed (D246 Q5 A): Review certificate
  /// opens the certificate step with the new fingerprint.
  final bool certificate;

  /// Stash's network rules refused: no sign-in fixes it.
  final StashBlockedFailure? blocked;

  @override
  ConsumerState<_AuthBanner> createState() => _AuthBannerState();
}

class _AuthBannerState extends ConsumerState<_AuthBanner> {
  /// A Retry of an unread sign-in is running: its button is off.
  bool _retrying = false;

  Future<void> _retry() async {
    setState(() => _retrying = true);
    await retryUnreadSignIn(context, ref);
    if (mounted) setState(() => _retrying = false);
  }

  @override
  Widget build(BuildContext context) {
    final bool proxy = widget.proxy;
    final bool certificate = widget.certificate;
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final StashBlockedFailure? blocked = widget.blocked;
    // A changed certificate is the real cause (D223), before an unread
    // sign-in.
    final bool unread =
        !certificate &&
        blocked == null &&
        ref.watch(credentialsUnreadProvider);
    return Semantics(
      key: AdaptiveShell.authBannerKey,
      container: true,
      liveRegion: true,
      child: ColoredBox(
        color: p.raised,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            StashTokens.space4,
            StashTokens.space1,
            StashTokens.space2,
            StashTokens.space1,
          ),
          child: Row(
            children: <Widget>[
              Icon(
                Icons.lock_outline_rounded,
                size: StashTokens.iconXs,
                color: p.dangerInk,
              ),
              const SizedBox(width: StashTokens.space2),
              Expanded(
                child: Text(
                  certificate
                      ? l.certificateChangedTitle
                      : blocked != null
                      ? switch (blocked.block) {
                          StashBlock.publicAccess => l.shellPublicBlockedBanner,
                          StashBlock.untrustedProxy =>
                            l.shellUntrustedProxyBanner,
                        }
                      : unread
                      ? l.credentialsUnreadBanner
                      : proxy
                      ? l.shellProxyBanner
                      : l.shellAuthBanner,
                  style: Theme.of(context).textTheme.labelMedium,
                ),
              ),
              StashButton(
                label: certificate
                    ? l.certificateChangedAction
                    : unread
                    ? l.credentialsUnreadRetry
                    : l.authRecoveryAction,
                onPressed: unread
                    ? (_retrying ? null : _retry)
                    : () => openEditActiveServer(
                        context,
                        ref,
                        proxy: proxy,
                        // Stash's refusal is checked again at once too.
                        certificate: certificate || blocked != null,
                      ),
                size: StashButtonSize.small,
                variant: StashButtonVariant.text,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The active server reports that its database needs an update (A7, in
/// session; [migrationNeededProvider]): a strip whose one action opens the
/// setup flow's migration branch for that server.
class _MigrationBanner extends StatelessWidget {
  const _MigrationBanner({required this.server});
  final StashServer server;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    return Semantics(
      key: AdaptiveShell.migrationBannerKey,
      container: true,
      liveRegion: true,
      child: ColoredBox(
        color: p.raised,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            StashTokens.space4,
            StashTokens.space1,
            StashTokens.space2,
            StashTokens.space1,
          ),
          child: Row(
            children: <Widget>[
              Icon(
                Icons.system_update_alt_rounded,
                size: StashTokens.iconXs,
                color: p.queued,
              ),
              const SizedBox(width: StashTokens.space2),
              Expanded(
                child: Text(
                  l.shellMigrationBanner,
                  style: Theme.of(context).textTheme.labelMedium,
                ),
              ),
              StashButton(
                key: const ValueKey<String>('adaptive-shell-migration-open'),
                label: l.shellMigrationAction,
                onPressed: () =>
                    context.push(ConnectionRoutes.migrateServer(server.id)),
                size: StashButtonSize.small,
                variant: StashButtonVariant.text,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The saved server's Stash is older than the minimum or has no readable
/// version (B2-1, A9, D31; [serverVersionWatchProvider]): the too-old or
/// unreadable-version message, with "Edit server" and "Switch server". The
/// too-old notice can be dismissed.
class _VersionBanner extends ConsumerWidget {
  const _VersionBanner({required this.unsupported});
  final UnsupportedServerVersion unsupported;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final String found = unsupported.version ?? l.connectionUnknownVersion;
    final String message = unsupported.tooOld
        ? l.connectionServerTooOld(found, kMinimumStashVersion)
        : unreadableVersionText(l, unsupported.version);
    final StashServer? server = ref.watch(activeServerProvider);
    return Semantics(
      key: AdaptiveShell.versionBannerKey,
      container: true,
      liveRegion: true,
      child: ColoredBox(
        color: p.raised,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            StashTokens.space4,
            StashTokens.space1,
            StashTokens.space2,
            StashTokens.space1,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.only(top: StashTokens.space1),
                    child: Icon(
                      Icons.error_outline_rounded,
                      size: StashTokens.iconXs,
                      color: p.dangerInk,
                    ),
                  ),
                  const SizedBox(width: StashTokens.space2),
                  Expanded(
                    child: Text(
                      message,
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                  ),
                  if (unsupported.tooOld)
                    StashIconButton(
                      key: const ValueKey<String>(
                        'adaptive-shell-version-dismiss',
                      ),
                      icon: Icons.close_rounded,
                      semanticLabel: MaterialLocalizations.of(
                        context,
                      ).closeButtonTooltip,
                      onPressed: () => ref
                          .read(tooOldDismissalProvider.notifier)
                          .dismiss(unsupported.version),
                    ),
                ],
              ),
              Wrap(
                alignment: WrapAlignment.end,
                spacing: StashTokens.space1,
                children: <Widget>[
                  StashButton(
                    key: const ValueKey<String>('adaptive-shell-version-edit'),
                    label: l.authRecoveryAction,
                    onPressed: () => context.push(
                      server == null
                          ? ConnectionRoutes.servers
                          : ConnectionRoutes.editServer(server.id),
                    ),
                    size: StashButtonSize.small,
                    variant: StashButtonVariant.text,
                  ),
                  StashButton(
                    key: const ValueKey<String>(
                      'adaptive-shell-version-switch',
                    ),
                    label: l.chooserSwitchTooltip,
                    onPressed: () => showServerChooser(context),
                    size: StashButtonSize.small,
                    variant: StashButtonVariant.text,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
