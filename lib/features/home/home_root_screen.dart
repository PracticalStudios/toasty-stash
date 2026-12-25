import '../foryou/ui/foryou_card_feedback.dart';

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart' show kTouchSlop;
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
import '../browse/domain/sort.dart';
import '../browse/state/browse_query.dart';
import '../browse/state/sort_memory.dart';
import '../browse/thumbs/card_preview_scope.dart';
import '../browse/ui/browse_strings.dart';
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
import 'domain/home_foryou_sort.dart' show allowsForYouSort, forYouSortKey;
import 'domain/home_rows.dart';
import 'state/first_load_line.dart';
import 'state/home_chip_prefetcher.dart';
import 'state/home_controller.dart';
import 'state/home_lists.dart';
import 'state/home_retap.dart';
import 'ui/first_load_line_view.dart';
import 'ui/foryou_list.dart';
import 'ui/front_page_editor.dart';
import 'ui/home_chip_bar.dart';
import 'ui/home_chip_switcher.dart';
import 'ui/home_header_bar.dart';
import 'ui/home_sort_window.dart';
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

class _HomeViewState extends ConsumerState<HomeView>
    with WidgetsBindingObserver {
  RestorationBucket? _bucket;

  /// The app is in front (the prefetch pauses in the background).
  bool _inFront = true;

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

  /// Where the last finger went down (a move is a drag only past the slop).
  Offset? _touchDownAt;

  /// Horizontal scrollables a finger started and that have not stopped yet
  /// (a fling goes on after the finger lifts).
  final Set<BuildContext> _fingerScrolls = <BuildContext>{};

  /// How many finger-started horizontal scrolls are tracked (tests only).
  @visibleForTesting
  int get fingerScrollCount => _fingerScrolls.length;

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
    WidgetsBinding.instance.addObserver(this);
    _inFront =
        (WidgetsBinding.instance.lifecycleState ?? AppLifecycleState.resumed) ==
        AppLifecycleState.resumed;
    ServicesBinding.instance.restorationManager.rootBucket.then(_attach);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final bool front = state == AppLifecycleState.resumed;
    // Told to the prefetcher at once: a paused app builds no frame.
    ref.read(homeChipPrefetcherProvider).setAppFront(front);
    if (front == _inFront) return;
    setState(() => _inFront = front);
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
    WidgetsBinding.instance.removeObserver(this);
    _fingerScrolls.clear();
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

  /// The query a held row chip opens in Browse: the chip's remembered
  /// sort when one is picked (a random one with a fresh seed), else the
  /// row's own.
  BrowseQuery _heldQuery(HomeRowSpec r) {
    final SortSpec? pick = ref.read(sortMemoryProvider).homeChips[r.contentKey];
    // The list page cannot sort by For you: it opens with the row's own
    // stored sort, the same as after Reset to default.
    if (pick == null || pick.key == forYouSortKey) return r.query;
    return r.query.copyWith(
      sort: pick.withResolvedRandom(math.Random().nextInt),
    );
  }

  /// The Sort chip (and Reshuffle beside it while the sort is Random) at
  /// the bar's end while a row chip is shown; none on For you (D141).
  List<HomeChipAction> _sortActions(
    AppLocalizations l,
    HomeRowSpec? row,
    BrowseQuery? shown,
  ) {
    if (row == null || shown == null) return const <HomeChipAction>[];
    final SortSpec sort = shown.sort;
    // For you has no direction: the face shows a sparkle and no arrow.
    final bool forYou = sort.key == forYouSortKey;
    final String name = forYou
        ? l.forYouLabel
        : BrowseStrings.sortLabel(l, row.kind, sort.key);
    return <HomeChipAction>[
      HomeChipAction(
        key: HomeChipBar.sortButtonKey,
        icon: forYou
            ? Icons.auto_awesome_rounded
            : sort.isRandom
            ? Icons.shuffle_rounded
            : sort.direction == SortDirection.asc
            ? Icons.arrow_upward_rounded
            : Icons.arrow_downward_rounded,
        label: name,
        semanticLabel: l.browseSortButton(name),
        onTap: null,
        onTapAt: (BuildContext chip) => unawaited(
          holdHomePrefetch<void>(
            ref,
            showHomeSortWindow(
              context,
              anchor: chip,
              kind: row.kind,
              contentKey: row.contentKey,
              stored: row.query.sort,
              forYou: allowsForYouSort(row),
              onReshuffle: () => unawaited(
                ref.read(homeRowListProvider(row).notifier).refresh(),
              ),
              onCustomize: () {
                if (mounted) showFrontPageEditor(context, ref);
              },
            ),
          ),
        ),
      ),
      // D66.3: a Random sort offers a reshuffle beside Sort; it reads the
      // row again with a new seed and the list scrolls to the top.
      if (sort.isRandom)
        HomeChipAction(
          key: HomeChipBar.reshuffleButtonKey,
          icon: Icons.shuffle_rounded,
          semanticLabel: l.browseReshuffle,
          onTap: () => ref.read(homeRowListProvider(row).notifier).refresh(),
        ),
    ];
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

  /// A route or window on the root navigator lies over the tabs (a page
  /// such as "All For you settings", the player, a dialog). Asked by the
  /// prefetcher while it waits; a route of Home's own branch is seen by
  /// [ModalRoute.isCurrentOf] in build. Null: nothing covers Home; else a
  /// future that completes when the covering route is popped.
  Future<void>? _coveredOnRoot() {
    if (!mounted) return null;
    // The top route of the root navigator (popUntil stops at once: its
    // predicate is true for the first route it is asked about).
    Route<Object?>? top;
    Navigator.of(context, rootNavigator: true).popUntil((Route<Object?> r) {
      top = r;
      return true;
    });
    final Route<Object?>? route = top;
    final BuildContext? content = route is ModalRoute<Object?>
        ? route.subtreeContext
        : null;
    if (route == null || content == null) return null;
    // Covered unless Home is drawn inside that top route.
    bool inside = false;
    context.visitAncestorElements((Element e) {
      inside = identical(e, content);
      return !inside;
    });
    // Covered: the answer is the route's own pop, so the prefetcher sleeps
    // until it closes instead of asking at 4 Hz.
    return inside ? null : route.popped.then((Object? _) {});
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
    // The chip prefetcher lives while Home is mounted; it reads card data
    // once the first screen is up (or 10 s in). A touch holds only pictures.
    final HomeChipPrefetcher prefetcher = ref.watch(homeChipPrefetcherProvider);
    // Home is the shown tab (its ticker mode is on), the top route of its
    // branch and the app is in front; else the prefetch pauses.
    prefetcher.coverProbe = _coveredOnRoot;
    prefetcher.setVisible(
      _inFront &&
          TickerMode.valuesOf(context).enabled &&
          (ModalRoute.isCurrentOf(context) ?? true),
    );
    final String selected = ref.watch(homeSelectedChipProvider);
    final bool ready = home.phase == HomePhase.ready;
    // D114 Q4 A: Watch later is not a Home chip. It lives on the Saved
    // screen (Browse › Saved) only; the chip row keeps feed sections
    // (For you and the saved front-page rows).
    final List<HomeRowSpec> rows = !ready ? const <HomeRowSpec>[] : home.rows;
    final List<HomeChipSpec> chips = <HomeChipSpec>[
      HomeChipSpec(id: homeForYouChip, label: l.forYouLabel),
      for (final HomeRowSpec r in rows)
        HomeChipSpec(
          id: homeRowChipId(r),
          label: HomeStrings.rowTitle(l, r),
          identity: r.contentKey,
        ),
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
    // The shown row's query as the list reads it now: the chip's picked
    // sort (Home's Sort chip) or the row's stored one; a random sort
    // carries its current seed.
    final HomeRowSpec? rowSpec = spec;
    final BrowseQuery? shownQuery = rowSpec == null
        ? null
        : ref.watch(
                homeRowListProvider(rowSpec)
                    .select((HomeListState s) => s.query),
              ) ??
              rowSpec.query;
    // The shown row is sorted by For you (its list's query says so).
    final bool forYouShown = shownQuery?.sort.key == forYouSortKey;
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
    return Focus(
      // Keys and the D-pad count as input; the node itself takes no focus.
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: (FocusNode _, KeyEvent _) {
        // A key on a chip (the D-pad choosing it) keeps every warm-up: the
        // key reaches Home before the chip is selected. Other keys keep the
        // open chip's.
        final BuildContext? at = FocusManager.instance.primaryFocus?.context;
        prefetcher.noteKey(
          onChipBar: at?.findAncestorWidgetOfExactType<HomeChipBar>() != null,
        );
        return KeyEventResult.ignored;
      },
      child: NotificationListener<ScrollNotification>(
        // A fling goes on after the finger lifts: a vertical scroll counts
        // as input all along; a horizontal one (the chip bar, the For you
        // photo-set shelf) counts from the finger down until it stops.
        onNotification: (ScrollNotification n) {
          // The chip bar scrolls itself to the chosen chip (a horizontal
          // scroll no finger made): that is not input and must not give up
          // the chosen chip's warm-ups.
          final BuildContext? scroller = n.context;
          // A scroll view disposed mid-glide sends no end notification:
          // drop the dead ones so the set cannot grow (memory leak rule).
          _fingerScrolls.removeWhere((BuildContext c) => !c.mounted);
          final bool horizontal = n.metrics.axis == Axis.horizontal;
          if (horizontal && scroller != null) {
            if (n is ScrollStartNotification && n.dragDetails != null) {
              _fingerScrolls.add(scroller);
            }
          }
          final bool byUser =
              n is ScrollStartNotification && n.dragDetails != null ||
              n is ScrollUpdateNotification && n.dragDetails != null;
          final bool gliding =
              horizontal &&
              scroller != null &&
              _fingerScrolls.contains(scroller);
          if (!horizontal || byUser || gliding) {
            prefetcher.noteInput();
          }
          if (n is ScrollEndNotification && scroller != null) {
            _fingerScrolls.remove(scroller);
          }
          return false;
        },
        child: Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: (PointerDownEvent e) {
            _touchDownAt = e.position;
            prefetcher.noteTouch();
          },
          // A tap wobbles by a few pixels: only a move past the touch slop
          // is a drag.
          onPointerMove: (PointerMoveEvent e) {
            final Offset? from = _touchDownAt;
            if (from == null || (e.position - from).distance > kTouchSlop) {
              prefetcher.noteInput();
            }
          },
          onPointerSignal: (_) => prefetcher.noteInput(),
          child: Semantics(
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
                        initialOffset: shown == _offsetChip
                            ? _pendingOffset
                            : null,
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
                          sortKey: const OrdinalSortKey(
                            HomeView.headerReadOrder,
                          ),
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
                          sortKey: const OrdinalSortKey(
                            HomeView.firstLoadReadOrder,
                          ),
                          child: const FirstLoadLineView(),
                        ),
                        Semantics(
                          container: true,
                          explicitChildNodes: true,
                          sortKey: const OrdinalSortKey(
                            HomeView.chipsReadOrder,
                          ),
                          child: HomeChipBar(
                            chips: chips,
                            selected: shown,
                            onSelect: (String id) => _select(id, order, shown),
                            onInView: prefetcher.noteVisibleChips,
                            // D141: a long press on For you opens its quick window.
                            onLongPress: (String id, BuildContext chipContext) {
                              if (id == homeForYouChip) {
                                unawaited(
                                  showForYouQuickWindow(
                                    context,
                                    anchor: chipContext,
                                  ),
                                );
                                return;
                              }
                              // A row chip: its list opens in Browse, above Home
                              // (the page "See more" opens), with the sort shown.
                              for (final HomeRowSpec r in rows) {
                                if (homeRowChipId(r) != id) continue;
                                openListInBrowse(
                                  context,
                                  ref,
                                  r == rowSpec && !forYouShown
                                      ? shownQuery!
                                      : _heldQuery(r),
                                );
                                return;
                              }
                            },
                            actions: _sortActions(l, rowSpec, shownQuery),
                            onSearch: () => ref
                                .read(navIntentsProvider)
                                .push(SearchRoutes.location(SearchOrigin.home)),
                            showSearch: false,
                            // Customize rows is the Sort window's last row; with no
                            // saved rows there is no row chip and so no Sort chip,
                            // and the chip stays so the editor stays reachable. It
                            // shows once a read has found no rows, so users with
                            // rows never see it while the rows load.
                            showCustomize: ready && rows.isEmpty,
                            onCustomize: ready && rows.isEmpty
                                ? () => showFrontPageEditor(context, ref)
                                : null,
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
                                ? () => ref
                                      .read(homeControllerProvider.notifier)
                                      .load()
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
          ),
        ),
      ),
    );
  }
}
