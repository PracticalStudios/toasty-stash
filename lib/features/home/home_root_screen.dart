import '../foryou/ui/foryou_card_feedback.dart';

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart' show OrdinalSortKey;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/launch/launch_reveal.dart';
import '../../app/router/nav_intents.dart';
import '../../app/session/server_session.dart';
import '../../app/session/session_providers.dart';
import '../../app/shell/auto_hide_bars.dart';
import '../../app/theme/tokens.dart';
import '../../core/offline/connectivity.dart';
import '../../core/result.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/ui.dart';
import '../browse/state/library_counts.dart' show libraryCountsProvider;
import '../browse/data/browse_source.dart';
import '../browse/model/browse_item.dart';
import '../browse/model/browse_kind.dart';
import '../browse/thumbs/card_preview_scope.dart';
import '../browse/ui/browse_card.dart' show galleryGridDelegate;
import '../browse/ui/card_menu_kinds.dart' show cardHasMenu;
import '../connection/auth_recovery.dart';
import '../connection/moved_server_recovery.dart';
import '../feed/work/feed_background_build.dart'
    show FeedBuildTrigger, FeedIndexBackground;
import '../feed/work/feed_background_provider.dart';
import '../foryou/ui/foryou_quick_window.dart';
import '../search/search_routes.dart';
import '../settings/prefs/app_preferences.dart';
import 'data/home_source.dart';
import 'domain/home_rows.dart';
import 'state/first_load_line.dart';
import 'state/home_controller.dart';
import 'state/home_lists.dart';
import 'state/home_retap.dart';
import 'ui/first_load_line_view.dart';
import 'ui/foryou_list.dart';
import 'ui/front_page_editor.dart';
import 'ui/home_chip_bar.dart';
import 'ui/home_chip_switcher.dart';
import 'ui/home_header_bar.dart';
import 'ui/home_shelf.dart';
import 'ui/home_strings.dart';
import 'ui/item_open.dart';
import 'ui/recent_row_card.dart';

part 'home_root_parts.dart';
part 'home_chip_list.dart';

/// Root of the Home destination (D34, D36.2, D142): a compact header above
/// the chip row (no server avatar, D41.2); below it ONLY the selected
/// chip's content as the YouTube-style list (D28 columns). "For you" (first,
/// selected by default) comes from the shared For you engine; a saved
/// front-page row's chip lists that row's filter results, paged. The bar
/// hides and returns with the shell's auto-hiding bars (D33 values).
class HomeRootScreen extends ConsumerWidget {
  const HomeRootScreen({super.key});

  static const Key searchButtonKey = HomeHeaderBar.searchButtonKey;
  static const Key customizeButtonKey = HomeChipBar.customizeButtonKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    // D85.4: the moved-server recovery lives while signed in (a lazy
    // notifier would otherwise never start its connectivity listener);
    // its offer line in the list below shows itself only when the saved
    // Stash is recognised at a new address.
    ref.listen<MovedServerRecoveryState>(
      movedServerRecoveryProvider,
      (_, _) {},
    );
    final HomeSource? source = ref.watch(homeSourceProvider);
    if (source == null) {
      final AsyncValue<ServerSession?> session = ref.watch(
        serverSessionProvider,
      );
      return Scaffold(
        body: SafeArea(
          // D172 Q4 C: the session spinner waits 0.3 s, then stays 0.5 s.
          child: SpinnerGate(
            loading: session.isLoading,
            // D182 Q2 A: the spinner and "no server" crossfade.
            swap: true,
            spinner: Center(
              child: Semantics(
                label: l.browseSessionLoading,
                child: const StashSpinner(),
              ),
            ),
            builder: (BuildContext context) => Center(
              child: SingleChildScrollView(
                child: StateBlock(
                  kind: StateBlockKind.empty,
                  icon: Icons.dns_outlined,
                  title: l.browseNoServerTitle,
                  message: l.browseNoServerBody,
                ),
              ),
            ),
          ),
        ),
      );
    }
    return const AutoHideBarsRegion(child: Scaffold(body: HomeView()));
  }
}

/// The bar over the selected chip's list. Keeps the selected chip and the
/// list position in the restoration data, so both come back after the
/// app is killed.
class HomeView extends ConsumerStatefulWidget {
  const HomeView({super.key});

  /// Child of the root restoration bucket this screen owns (the widget
  /// tree's buckets below the shell do not come back after a restart;
  /// see `BrowseRestorationHost`).
  static const String bucketId = 'champ.home.view';

  /// Chip switch: the old list fades out, the new one slides in
  /// (`mockups/home-chips` `swap`).
  static const Duration switchIn = Duration(milliseconds: 260);
  static const Duration switchOut = Duration(milliseconds: 110);

  /// Key of the list shown for chip [id].
  static Key listOf(String id) => ValueKey<String>('home-list-$id');

  /// Screen-reader (TalkBack) order of Home's three parts (review r1
  /// P2-1): the header (logo, then Search), then the chip row (the chips,
  /// then Customize), then the list.
  static const double headerReadOrder = 0;
  static const double firstLoadReadOrder = 0.5;
  static const double chipsReadOrder = 1;
  static const double listReadOrder = 2;

  @override
  ConsumerState<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends ConsumerState<HomeView> {
  RestorationBucket? _bucket;

  /// Restored chip, applied once the rows are known.
  String? _pendingChip;

  /// Restored offset of chip [_offsetChip], applied once that chip's
  /// list has items.
  double? _pendingOffset;
  String? _offsetChip;

  /// Direction of the last switch (+1 = to a chip on the right).
  int _dir = 0;

  /// Bumped by a tap on the selected chip: its list scrolls to the top.
  int _toTop = 0;
  int _forYouRetap = 0;

  /// Where For you was, so a row chip and back return to that place
  /// (D47, NAV-BUG-05). Rows start at their top.
  final Map<String, double> _kept = <String, double>{};

  /// Bumped on every chip entered: a row list kept alive by the switch
  /// goes back to its top (P2-7).
  int _entered = 0;

  /// Shows chip [id] at its kept place (For you) or at the top.
  void _enter(String id) {
    _entered++;
    final double? kept = _kept[id];
    _pendingOffset = kept;
    _offsetChip = kept == null ? null : id;
    _write(id, kept ?? 0);
  }

  @override
  void initState() {
    super.initState();
    ServicesBinding.instance.restorationManager.rootBucket.then(_attach);
  }

  void _attach(RestorationBucket? root) {
    if (!mounted || root == null) return;
    final RestorationBucket bucket = root.claimChild(
      HomeView.bucketId,
      debugOwner: this,
    );
    _bucket = bucket;
    final String? chip = bucket.read<String>('chip');
    final double? offset = bucket.read<double>('offset');
    if (chip == null) return;
    setState(() {
      if (chip != homeForYouChip) _pendingChip = chip;
      if (offset != null && offset > 0) {
        _pendingOffset = offset;
        _offsetChip = chip;
      }
    });
  }

  @override
  void dispose() {
    _bucket?.dispose();
    super.dispose();
  }

  void _write(String chip, double offset) {
    final RestorationBucket? b = _bucket;
    if (b == null) return;
    b.write<String>('chip', chip);
    b.write<double>('offset', offset);
    // Sent now: an idle list draws no frame that would send it.
    ServicesBinding.instance.restorationManager.flushData();
  }

  void _select(String id, List<String> order, String current) {
    ShellBars.maybeOf(context)?.controller.show();
    if (id == current) {
      // D141: For you scrolls up, or refreshes if already at the top.
      setState(() {
        if (id == homeForYouChip) {
          _forYouRetap++;
        } else {
          _toTop++;
        }
      });
      return;
    }
    _pendingChip = null;
    _dir = (order.indexOf(id) - order.indexOf(current)).sign;
    ref.read(homeSelectedChipProvider.notifier).select(id);
    _enter(id);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final HomeState home = ref.watch(homeControllerProvider);
    // System back returns Home to For you (D47): slide in from the left
    // and keep that choice in the restoration data.
    ref.listen<String>(homeSelectedChipProvider, (String? was, String now) {
      if (now != homeForYouChip || was == now) return;
      _dir = -1;
      _enter(now);
    });
    final String selected = ref.watch(homeSelectedChipProvider);
    final bool ready = home.phase == HomePhase.ready;
    // D114 Q4 A: Watch later is not a Home chip. It lives on the Saved
    // screen (Browse › Saved) only; the chip row keeps feed sections
    // (For you and the saved front-page rows).
    final List<HomeRowSpec> rows = !ready ? const <HomeRowSpec>[] : home.rows;
    final List<HomeChipSpec> chips = <HomeChipSpec>[
      HomeChipSpec(id: homeForYouChip, label: l.forYouLabel),
      for (final HomeRowSpec r in rows)
        HomeChipSpec(id: homeRowChipId(r), label: HomeStrings.rowTitle(l, r)),
    ];
    final List<String> order = <String>[
      for (final HomeChipSpec c in chips) c.id,
    ];
    // The restored chip, once the rows are known (gone: For you).
    final String? pending = _pendingChip;
    if (pending != null && home.phase != HomePhase.loading) {
      _pendingChip = null;
      if (order.contains(pending)) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            ref.read(homeSelectedChipProvider.notifier).select(pending);
          }
        });
      } else {
        _pendingOffset = null;
      }
    }
    HomeRowSpec? spec;
    for (final HomeRowSpec r in rows) {
      if (homeRowChipId(r) == selected) spec = r;
    }
    // A selected row that is not listed (still loading, or edited away)
    // shows For you; once the rows are known the choice falls back.
    final String shown = spec == null ? homeForYouChip : selected;
    if (shown != selected && home.phase != HomePhase.loading) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _pendingChip == null) {
          ref.read(homeSelectedChipProvider.notifier).select(shown);
        }
      });
    }
    // D66.3: a shown random-sorted row offers a Reshuffle chip; it reads
    // the row again with a new seed and the list scrolls to the top.
    final HomeRowSpec? rowSpec = spec;
    final VoidCallback? reshuffle =
        rowSpec != null && rowSpec.query.sort.isRandom
        ? () => ref.read(homeRowListProvider(rowSpec).notifier).refresh()
        : null;
    final EdgeInsets pad = MediaQuery.paddingOf(context);
    final double chipBar = HomeChipBar.heightOf(context);
    // D195: the first-load line sits between the header and the chips
    // while it shows; the list starts below it.
    final double firstLoad = FirstLoadLineView.heightOf(
      context,
      ref.watch(firstLoadLineProvider.select((FirstLoadLine s) => s.visible)),
    );
    final double bar = HomeHeaderBar.height + firstLoad + chipBar;
    final double slide = 28.0 * _dir;
    final Key shownKey = HomeView.listOf(shown);
    return Semantics(
      // One parent for the three ordered parts below, so their sort keys
      // compare with each other only.
      container: true,
      explicitChildNodes: true,
      child: Stack(
        children: <Widget>[
          // D68: on every chip, one-column lists play the centre card and
          // any thumbnail previews while held (the chip bar on top is not
          // part of the list).
          // P2-1: TalkBack reads the header, then the chip row, then the
          // list. Without explicit order the header and the chip row touch
          // and Flutter's geometric sort reads them as one line by left edge
          // (Search after Customize), and on wide screens the cards before
          // the chips.
          Semantics(
            container: true,
            explicitChildNodes: true,
            sortKey: const OrdinalSortKey(HomeView.listReadOrder),
            child: CardPreviewScope(
              insets: EdgeInsets.only(top: pad.top + bar),
              // ux-motion r1 P2-7: built before the fade, the last two
              // lists kept alive, each list its own layer.
              child: HomeChipSwitcher(
                switchIn: HomeView.switchIn,
                switchOut: HomeView.switchOut,
                inCurve: AutoHideBarsSpec.curve,
                slide: slide,
                child: HomeChipList(
                  key: shownKey,
                  chipId: shown,
                  spec: spec,
                  top: pad.top + bar,
                  toTop: _toTop,
                  forYouRetap: _forYouRetap,
                  shownAt: _entered,
                  initialOffset: shown == _offsetChip ? _pendingOffset : null,
                  onRestored: () => _pendingOffset = null,
                  onOffset: (double o) => _write(shown, o),
                  onKeep: shown == homeForYouChip
                      ? (double o) => _kept[homeForYouChip] = o
                      : null,
                ),
              ),
            ),
          ),
          // The header and chip row slide together under the status-bar
          // fill by their combined height as the bars hide (D36.1, D142).
          Positioned(
            top: pad.top,
            left: 0,
            right: 0,
            child: ShellBarsSlide(
              travel: bar,
              up: true,
              fade: true,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Semantics(
                    container: true,
                    explicitChildNodes: true,
                    sortKey: const OrdinalSortKey(HomeView.headerReadOrder),
                    child: HomeHeaderBar(
                      searchLabel: l.homeSearchButton,
                      logoLabel: l.homeScrollToTop,
                      onSearch: () => ref
                          .read(navIntentsProvider)
                          .push(SearchRoutes.location(SearchOrigin.home)),
                      // D142: scroll the current list without loading it
                      // again.
                      onLogoTap: () => setState(() => _toTop++),
                    ),
                  ),
                  // D195: read after the header, before the chips.
                  Semantics(
                    container: true,
                    sortKey: const OrdinalSortKey(HomeView.firstLoadReadOrder),
                    child: const FirstLoadLineView(),
                  ),
                  Semantics(
                    container: true,
                    explicitChildNodes: true,
                    sortKey: const OrdinalSortKey(HomeView.chipsReadOrder),
                    child: HomeChipBar(
                      chips: chips,
                      selected: shown,
                      onSelect: (String id) => _select(id, order, shown),
                      // D141: a long press on For you opens its quick window.
                      onLongPress: (String id, BuildContext chipContext) {
                        if (id == homeForYouChip) {
                          unawaited(
                            showForYouQuickWindow(context, anchor: chipContext),
                          );
                        }
                      },
                      onSearch: () => ref
                          .read(navIntentsProvider)
                          .push(SearchRoutes.location(SearchOrigin.home)),
                      showSearch: false,
                      onCustomize: ready
                          ? () => showFrontPageEditor(context, ref)
                          : null,
                      onReshuffle: reshuffle,
                      rowsLoading: home.phase == HomePhase.loading,
                      // The first arrival of the rows is their first
                      // showing: no D245 join (owner 2026-10-18).
                      rowsArrived: ready,
                      // D57.7–8: unreachable rows reload by themselves when
                      // the server answers; no Retry chip for that.
                      onRetryRows:
                          home.phase == HomePhase.error &&
                              !isConnectivityFailure(
                                home.failure ?? const UnknownFailure(''),
                              )
                          ? () =>
                                ref.read(homeControllerProvider.notifier).load()
                          : null,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: pad.top,
            child: ColoredBox(color: HomeChipBar.background(context)),
          ),
        ],
      ),
    );
  }
}
