import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/load_shape.dart';
import '../../../app/shell/auto_hide_bars.dart' show ShellBars;
import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../browse/model/browse_kind.dart';
import '../../browse/thumbs/card_preview_scope.dart';
import '../../browse/ui/browse_strings.dart';
import '../../browse/ui/play_all.dart';
import '../../home/state/home_lists.dart';
import '../../home/ui/home_chip_bar.dart';
import '../data/entity_detail_source.dart'
    show ExactDetailCounts, entityDetailSourceProvider;
import '../domain/entity_chip_counts.dart';
import '../domain/entity_detail.dart';
import '../domain/entity_related.dart';
import '../state/entity_channel.dart';
import '../state/entity_detail_controller.dart' show entityRelatedProvider;
import 'entity_about_block.dart';
import 'entity_channel_grid.dart';
export 'entity_channel_skeleton.dart';
import 'entity_channel_header.dart';
import 'entity_detail_layout.dart';
import 'entity_facts.dart' show entityAbout;
import 'entity_sections.dart' show EntityIncludeChildrenRow;

/// Performer, studio, tag and group pages in YouTube's channel style
/// (D52.3): the header (banner, avatar, name, stats, favorite, short
/// description, actions) scrolls away and Home's chip bar pins at the top
/// with Videos, Galleries, Images, Markers and Groups (each only when it
/// has content) and About (everything the page showed before: identity
/// links, description, the other shelves, facts, links, custom fields,
/// stash IDs, More). A content chip shows its endless grid.
///
/// Studio pages (D251) add a Performers chip after Images and have no
/// About chip: About is a folding block under the header
/// ([EntityAboutBlock]), folded each time the page opens. A link that asks
/// for the About chip opens the block; a studio with no content chips
/// shows it open and no chip row.
///
/// The selected chip is kept per entity (restoration and the session's
/// [entityChannelChipsProvider]); pages under a pushed page stay built,
/// so back returns with the chip and the scroll position (D47). Switching
/// chips keeps the header where it is; when it is scrolled away the new
/// chip starts at its own last place (or its top) under the pinned bar.
class EntityChannelPage extends ConsumerStatefulWidget {
  const EntityChannelPage({
    super.key,
    required this.detail,
    required this.actions,
    required this.specs,
    required this.about,
    required this.onRefresh,
    this.hasChildren = false,
    this.includeChildren = false,
    this.onIncludeChildren,
    this.showBack = false,
    this.onFlip,
    this.initialChip,
  });

  /// The chip to select when the page first opens (OC100), passed by the
  /// entry point that opened it (`?tab=<chip.id>`); null keeps the page's
  /// default (the chip this entity was left on, else the first with
  /// content).
  final EntityChannelChip? initialChip;

  final EntityDetail detail;
  final EntityDetailActions actions;

  /// Every related query of the page (per-kind sorts applied, D49.2).
  final List<RelatedSpec> specs;

  /// About's widgets, given the shelves that are not chips and the
  /// gutter.
  final List<Widget> Function(List<RelatedSpec> shelves, double gutter) about;
  final Future<void> Function() onRefresh;
  final bool hasChildren;
  final bool includeChildren;
  final ValueChanged<bool>? onIncludeChildren;
  final bool showBack;
  final VoidCallback? onFlip;

  static Key chipKey(String id) => ValueKey<String>('entity-chip-$id');
  static const Key listKey = ValueKey<String>('entity-channel-list');
  static const Key chipBarKey = ValueKey<String>('entity-channel-chips');

  /// How close to the end the next page is read (px), as on Home.
  static const double loadAhead = 1200;

  @override
  ConsumerState<EntityChannelPage> createState() => _EntityChannelPageState();
}

class _EntityChannelPageState extends ConsumerState<EntityChannelPage>
    with RestorationMixin {
  final RestorableStringN _chip = RestorableStringN(null);

  /// D84.15: a rotation keeps the card at the top of the channel list.
  final AnchoredScrollController _scroll = AnchoredScrollController(
    isItemKey: (Key key) =>
        key is ValueKey<String> && key.value.startsWith('entity-card-'),
  );
  final GlobalKey _header = GlobalKey();
  final GlobalKey _items = GlobalKey();

  /// Each chip's last offset while the header was scrolled away.
  final Map<EntityChannelChip, double> _offsets = <EntityChannelChip, double>{};

  /// One seed per page for a remembered random sort (stable paging).
  final int _seed = math.Random().nextInt(100000000);

  /// About's shelves are kept once About was shown.
  bool _aboutSeen = false;

  /// A studio's About block is open (D251 Q2d A: folded when the page
  /// opens, unless the entry asked for About). Not remembered.
  late bool _aboutOpen = widget.initialChip == EntityChannelChip.about;

  /// The About block, to bring its row back into view when it folds.
  final GlobalKey _aboutBlock = GlobalKey();

  /// A chip was picked here: the list under the bar then fades in over
  /// 150 ms (D245 Q1), so a page that just opened does not fade twice.
  bool _picked = false;

  /// The header height last written to the shape memory (D172), its key
  /// and the frame it was written in: it is written again only when it
  /// changes, not on every build.
  String? _headerKey;
  double _headerHeight = 0;
  Duration _headerAt = Duration.zero;

  /// A header size replaced within this time was a passing one (a resize
  /// drag), so it is dropped from the memory.
  static const Duration _headerSettle = Duration(milliseconds: 300);

  /// The chip shown in the last build.
  EntityChannelChip? _shown;
  RelatedSpec? _shownSpec;

  EntityKey get _key => (kind: widget.detail.kind, id: widget.detail.id);

  @override
  String? get restorationId =>
      'entity-channel-${widget.detail.kind.segment}-${widget.detail.id}';

  @override
  void restoreState(RestorationBucket? oldBucket, bool initialRestore) {
    registerForRestoration(_chip, 'chip');
  }

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _chip.dispose();
    _scroll.dispose();
    super.dispose();
  }

  RelatedSpec _resolved(RelatedSpec s) {
    if (s.query.sort.isRandomResolved) return s;
    return RelatedSpec(
      owner: s.owner,
      section: s.section,
      query: s.query.copyWith(
        sort: s.query.sort.withResolvedRandom((_) => _seed),
      ),
      groupId: s.groupId,
      depth: s.depth,
    );
  }

  double get _headerExtent {
    final RenderObject? box = _header.currentContext?.findRenderObject();
    return box is RenderBox && box.hasSize ? box.size.height : 0;
  }

  /// Writes the header height under [key] when it changed (key or
  /// height). A window resized by dragging gives a new width key every
  /// frame: a key replaced within [_headerSettle] of being written is
  /// forgotten, so one drag keeps one entry instead of filling the
  /// memory's 256 keys (and evicting the picture and cover flags).
  void _rememberHeader(String key, Duration now) {
    final double h = _headerExtent;
    if (h <= 0 || (key == _headerKey && h == _headerHeight)) return;
    final LoadShapeMemory memory = ref.read(loadShapeProvider);
    final String? before = _headerKey;
    if (before != null && before != key && now - _headerAt < _headerSettle) {
      memory.forget(before);
    }
    memory.remember(key, h);
    _headerKey = key;
    _headerHeight = h;
    _headerAt = now;
  }

  /// [fromBuild]: the call comes from a rebuild (no reader input). A next
  /// page that failed is not asked for again then, or a failing server would
  /// be hit every frame; a new scroll near the end, or the Retry control,
  /// asks again.
  void _onScroll({bool fromBuild = false}) {
    final RelatedSpec? spec = _shownSpec;
    if (spec == null || !_scroll.hasClients) return;
    if (fromBuild &&
        ref.read(entityChannelListProvider(spec)).moreFailure != null) {
      return;
    }
    final ScrollPosition pos = _scroll.position;
    if (pos.hasContentDimensions &&
        pos.extentAfter < EntityChannelPage.loadAhead) {
      unawaited(ref.read(entityChannelListProvider(spec).notifier).loadMore());
    }
  }

  void _select(EntityChannelChip chip) {
    ShellBars.maybeOf(context)?.controller.show();
    final EntityChannelChip? was = _shown;
    final double head = _headerExtent;
    if (chip == was) {
      // A tap on the selected chip: back to its top under the bar. A restore
      // still waiting must not pull the page back down against it.
      _restoreTo = null;
      if (_scroll.hasClients && _scroll.offset > head) {
        final Duration d = StashMotion.of(context, StashTokens.durPush);
        if (d > Duration.zero) {
          unawaited(
            _scroll.animateTo(head, duration: d, curve: StashTokens.easeSheet),
          );
        } else {
          // Reduced motion: animateTo asserts on a zero duration.
          _scroll.jumpTo(head);
        }
      }
      return;
    }
    final double at = _scroll.hasClients ? _scroll.offset : 0;
    if (was != null && at > head) _offsets[was] = at;
    setState(() {
      _chip.value = chip.id;
      _picked = true;
    });
    ref.read(entityChannelChipsProvider.notifier).remember(_key, chip);
    _restoreTo = null;
    final double? remembered = _offsets[chip];
    if (head > 0 && (at >= head || remembered != null)) {
      _restoreTo = math.max(head, remembered ?? head);
      _restoreHead = head;
      WidgetsBinding.instance.addPostFrameCallback((_) => _restore());
    }
  }

  /// Opens or folds a studio's About block. A fold from below the row (the
  /// block's "less") brings the row back to the top of the view.
  void _toggleAbout() {
    final bool folding = _aboutOpen;
    setState(() => _aboutOpen = !_aboutOpen);
    if (!folding) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final BuildContext? c = _aboutBlock.currentContext;
      if (!mounted || c == null) return;
      unawaited(
        Scrollable.ensureVisible(
          c,
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtStart,
        ),
      );
    });
  }

  /// Where the chip just picked should be put back (its remembered place),
  /// until the list can hold it; null when nothing is waiting.
  double? _restoreTo;
  double _restoreHead = 0;

  /// Puts the picked chip back at its remembered place once its list is
  /// long enough: right after the pick the list may still be short (not
  /// built, or loading), and a jump then would be clamped to its end. The
  /// wait ends when the jump lands, the list has no more to give, the
  /// reader scrolls, or another chip is picked.
  void _restore() {
    final double? target = _restoreTo;
    if (target == null || !mounted || !_scroll.hasClients) return;
    final ScrollPosition p = _scroll.position;
    if (!p.hasContentDimensions) return;
    final double max = math.max(_restoreHead, p.maxScrollExtent);
    if (max >= target) {
      _restoreTo = null;
      if (p.pixels != target) p.jumpTo(target);
      return;
    }
    final RelatedSpec? spec = _shownSpec;
    final HomeListState? list = spec == null
        ? null
        : ref.read(entityChannelListProvider(spec));
    // The list is short for good (no more to give, or a page failed and
    // nothing is loading): the nearest place it has.
    if (list == null ||
        (list.phase != HomeListPhase.loading &&
            !list.loadingMore &&
            (list.exhausted ||
                list.phase == HomeListPhase.error ||
                list.moreFailure != null))) {
      _restoreTo = null;
    }
    if (p.pixels != max && max >= _restoreHead) p.jumpTo(max);
  }

  // Takes every notification: a ScrollMetricsNotification (a page arrived,
  // the extent changed) is not a ScrollNotification.
  bool _onMetrics(Notification n) {
    if (_restoreTo == null) return false;
    if (n is ScrollMetricsNotification) {
      if (n.depth == 0) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _restore());
      }
    } else if (n is ScrollNotification && n.depth == 0) {
      if (n is ScrollStartNotification && n.dragDetails != null) {
        _restoreTo = null;
      } else if (n is ScrollUpdateNotification && n.dragDetails == null) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _restore());
      }
    }
    return false;
  }

  Future<void> _refresh(Iterable<RelatedSpec> lists) async {
    StashHaptics.light();
    await Future.wait<Object?>(<Future<Object?>>[
      widget.onRefresh(),
      for (final RelatedSpec s in lists)
        ref.read(entityChannelListProvider(s).notifier).refresh(),
    ]);
  }

  /// A list's phase for the chips, without rebuilding on each page.
  HomeListPhase _phaseOf(RelatedSpec s) => ref.watch(
    entityChannelListProvider(s).select((HomeListState v) => v.phase),
  );

  /// What the detail answer says a chip lists, when the page can trust it:
  /// only when at least one chip's count is above zero (a detail that
  /// carries no counts reads every chip's first page instead, as before).
  /// A chip with a count shows or hides by it and reads its list only when
  /// opened; the others are probed by their first page.
  int? Function(EntityChannelChip) _counts(Iterable<EntityChannelChip> chips) {
    final Map<EntityChannelChip, int?> known = <EntityChannelChip, int?>{
      for (final EntityChannelChip c in chips)
        c: entityChipCount(
          widget.detail,
          c,
          withChildren: widget.includeChildren,
        ),
    };
    final bool informed =
        ref.read(entityDetailSourceProvider) is ExactDetailCounts &&
        known.values.any((int? n) => n != null && n > 0);
    return (EntityChannelChip c) => informed ? known[c] : null;
  }

  String? _stats(
    AppLocalizations l,
    Map<EntityChannelChip, RelatedSpec> m,
    int? Function(EntityChannelChip) countOf,
  ) {
    final List<String> parts = <String>[];
    for (final MapEntry<EntityChannelChip, RelatedSpec> e in m.entries) {
      final int? total =
          countOf(e.key) ??
          ref.watch(
            entityChannelListProvider(e.value).select(
              (HomeListState v) =>
                  v.phase == HomeListPhase.ready ? v.total : null,
            ),
          );
      if (total == null || total <= 0) continue;
      final String? part = switch (e.key) {
        EntityChannelChip.videos => l.browseScenesCount(total),
        EntityChannelChip.galleries => l.browseGalleriesCount(total),
        EntityChannelChip.images => l.browseImagesCount(total),
        _ => null,
      };
      if (part != null) parts.add(part);
    }
    return parts.isEmpty ? null : parts.join(' · ');
  }

  static String _chipLabel(AppLocalizations l, EntityChannelChip c) =>
      switch (c) {
        EntityChannelChip.videos => l.entityChipVideos,
        EntityChannelChip.galleries => l.browseKindGalleries,
        EntityChannelChip.images => l.browseKindImages,
        EntityChannelChip.performers => l.browseKindPerformers,
        EntityChannelChip.markers => l.browseKindMarkers,
        EntityChannelChip.groups => l.browseKindGroups,
        EntityChannelChip.about => l.sceneSectionAbout,
      };

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final EntityDetail d = widget.detail;
    final bool studio = d is StudioEntity;
    final ({Map<EntityChannelChip, RelatedSpec> chips, List<RelatedSpec> about})
    split = splitChannelSpecs(<RelatedSpec>[
      for (final RelatedSpec s in widget.specs) _resolved(s),
    ]);
    // Content chips: shown once their first page has items (or failed,
    // so the retry shows); loading ones wait as placeholders.
    final int? Function(EntityChannelChip) countOf = _counts(split.chips.keys);
    final List<EntityChannelChip> shownChips = <EntityChannelChip>[];
    bool loading = false;
    for (final MapEntry<EntityChannelChip, RelatedSpec> e
        in split.chips.entries) {
      final int? known = countOf(e.key);
      if (known != null) {
        // Counted by the detail: no list is read until the chip opens.
        if (known > 0) shownChips.add(e.key);
        continue;
      }
      switch (_phaseOf(e.value)) {
        case HomeListPhase.ready || HomeListPhase.error:
          shownChips.add(e.key);
        case HomeListPhase.loading:
          loading = true;
        case HomeListPhase.empty:
          break;
      }
    }
    // D251 Q2a A: a studio's About is the block under the header, not a
    // chip; with no content chips the block shows open and no chip row.
    if (!studio) shownChips.add(EntityChannelChip.about);
    final bool noChips = studio && shownChips.isEmpty && !loading;
    final bool aboutOpen = studio && (_aboutOpen || noChips);

    // The chip to show: the one picked here, else the one this entity was
    // left on, else the first with content. One that turns out empty
    // gives way to the next with content (About when none has any).
    final EntityChannelChip? wanted = EntityChannelChip.fromId(
      _chip.value ??
          widget.initialChip?.id ??
          ref.read(entityChannelChipsProvider.notifier).of(_key),
    );
    EntityChannelChip chip;
    if (wanted != null &&
        (shownChips.contains(wanted) ||
            (split.chips.containsKey(wanted) &&
                countOf(wanted) == null &&
                _phaseOf(split.chips[wanted]!) == HomeListPhase.loading))) {
      chip = wanted;
    } else {
      chip = EntityChannelChip.about;
      for (final EntityChannelChip c in split.chips.keys) {
        final int? known = countOf(c);
        if (known != null) {
          if (known > 0) {
            chip = c;
            break;
          }
          continue;
        }
        final HomeListPhase ph = _phaseOf(split.chips[c]!);
        if (ph != HomeListPhase.empty) {
          chip = c;
          break;
        }
      }
    }
    _shown = chip;
    final RelatedSpec? spec = split.chips[chip];
    _shownSpec = spec;
    if (chip == EntityChannelChip.about || aboutOpen) _aboutSeen = true;
    if (_aboutSeen) {
      for (final RelatedSpec s in split.about) {
        ref.listen(entityRelatedProvider(s), (_, _) {});
      }
    }
    if (spec != null) {
      // A short first page: read on until the screen is full.
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _onScroll(fromBuild: true),
      );
    }
    // D172: remember how tall this header is, for the next skeleton.
    final String headerKey = LoadShapeMemory.entityHeader(
      widget.detail.kind.segment,
      widget.detail.id,
      MediaQuery.sizeOf(context).width,
      MediaQuery.textScalerOf(context).scale(1),
    );
    // An open About block is not the page's opening height (D251 Q2d A:
    // it opens folded), so only the folded header is remembered.
    if (!aboutOpen) {
      WidgetsBinding.instance.addPostFrameCallback((Duration now) {
        if (mounted) _rememberHeader(headerKey, now);
      });
    }

    // Read only where the bar has a button that needs the list's items.
    final bool playable =
        spec != null &&
        (spec.kind == BrowseKind.scene || spec.kind == BrowseKind.image) &&
        EntityChannelActions.watchPlayable(ref, spec);
    final double width = MediaQuery.sizeOf(context).width;
    final bool wide = width >= EntityChannelLayout.wideMinWidth;
    final double gutter = width < StashTokens.roomyContentWidth
        ? StashTokens.gutterCompact
        : StashTokens.gutterRoomy;
    final double barHeight = HomeChipBar.heightOf(context);
    final List<HomeChipSpec> chips = <HomeChipSpec>[
      for (final EntityChannelChip c in EntityChannelChip.values)
        if (shownChips.contains(c))
          HomeChipSpec(id: c.id, label: _chipLabel(l, c)),
    ];
    final String kindName = BrowseStrings.kindOne(l, d.kind);

    // D245 Q1: after a chip pick the list crossfades in over 150 ms (the
    // pane fade); the header and the bar stay still. A sliver cannot hold
    // the old list under the new one, so the new list fades in from
    // nothing at once (as `StashSliverStateFade` does for state blocks).
    // Under reduced motion it shows at once.
    Widget listSwap(Widget sliver) => _picked
        ? StashSliverStateFade(
            key: ValueKey<String>('entity-channel-fade-${chip.id}'),
            sliver: sliver,
          )
        : sliver;
    final List<Widget> content = spec == null
        ? <Widget>[
            // A studio's About is the block above (D251).
            if (!studio)
              listSwap(
                SliverList(
                  key: const ValueKey<String>('entity-channel-about'),
                  delegate: SliverChildListDelegate(
                    widget.about(split.about, gutter),
                  ),
                ),
              ),
          ]
        : <Widget>[
            if (widget.hasChildren)
              SliverToBoxAdapter(
                child: EntityIncludeChildrenRow(
                  label: d is StudioEntity
                      ? l.entityIncludeSubStudios
                      : l.entityIncludeSubTags,
                  value: widget.includeChildren,
                  gutter: gutter,
                  onChanged: (bool v) => widget.onIncludeChildren?.call(v),
                ),
              ),
            listSwap(
              EntityChannelGrid(
                listName: widget.detail.name,
                key: ValueKey<String>('entity-channel-${spec.key}'),
                spec: spec,
                gutter: gutter,
                itemsKey: _items,
              ),
            ),
          ];

    final Widget scroll = CustomScrollView(
      key: EntityChannelPage.listKey,
      controller: _scroll,
      restorationId: 'entity-channel-scroll',
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: <Widget>[
        SliverToBoxAdapter(
          child: KeyedSubtree(
            key: _header,
            child: _withAbout(
              open: aboutOpen,
              noChips: noChips,
              shelves: split.about,
              wide: wide,
              header: EntityChannelHeader(
                detail: d,
                actions: widget.actions,
                wide: wide,
                stats: _stats(l, split.chips, countOf),
                // D251 Q2b B: a studio's description is in the About row.
                description: studio ? null : entityAbout(d),
                onMore: () => _select(EntityChannelChip.about),
                showBack: widget.showBack,
                onFlip: widget.onFlip,
              ),
            ),
          ),
        ),
        if (!noChips)
          SliverPersistentHeader(
            pinned: true,
            delegate: _ChipBarDelegate(
              height: barHeight,
              child: HomeChipBar.sections(
                key: EntityChannelPage.chipBarKey,
                chips: chips,
                selected: chip.id,
                chipKeyOf: EntityChannelPage.chipKey,
                semanticLabel: l.entityChipsSemantic(d.name),
                rowsLoading: loading,
                actions: spec == null
                    ? const <HomeChipAction>[]
                    : EntityChannelActions.of(
                        context,
                        spec,
                        widget.actions,
                        widget.detail.name,
                        playable: playable,
                        waiting: ref.watch(playAllWaitingProvider) == spec.key,
                        stillShown: () =>
                            mounted &&
                            _shownSpec?.key == spec.key &&
                            _shownSpec?.query.sort.sortKey ==
                                spec.query.sort.sortKey,
                      ),
                onSelect: (String id) {
                  final EntityChannelChip? c = EntityChannelChip.fromId(id);
                  if (c != null) _select(c);
                },
              ),
            ),
          ),
        if (!noChips)
          const SliverToBoxAdapter(
            child: SizedBox(height: HomeChipBar.listTopGap),
          ),
        ...content,
        SliverToBoxAdapter(
          child: SizedBox(
            height: StashTokens.space6 + MediaQuery.paddingOf(context).bottom,
          ),
        ),
      ],
    );
    final Widget refreshable = RefreshIndicator(
      key: const ValueKey<String>('entity-refresh'),
      // Only the lists that were read (the shown chip, probed ones).
      onRefresh: () => _refresh(<RelatedSpec>[
        for (final MapEntry<EntityChannelChip, RelatedSpec> e
            in split.chips.entries)
          if (countOf(e.key) == null || e.key == chip) e.value,
      ]),
      notificationPredicate: (ScrollNotification n) => n.depth == 0,
      // D68.3 / D84.7: a long press plays a scene card's preview here too
      // (no autoplay on entity pages).
      child: CardPreviewScope(
        autoplay: false,
        child: NotificationListener<Notification>(
          onNotification: _onMetrics,
          child: scroll,
        ),
      ),
    );
    final int? total = spec == null
        ? null
        : ref.watch(
            entityChannelListProvider(spec).select(
              (HomeListState v) =>
                  v.phase == HomeListPhase.ready ? v.total : null,
            ),
          );
    return Semantics(
      container: true,
      label: kindName,
      explicitChildNodes: true,
      child: PositionCounter(
        total: total,
        sliverKey: _items,
        child: refreshable,
      ),
    );
  }

  /// [header], with a studio's About block under it (D251).
  Widget _withAbout({
    required bool open,
    required bool noChips,
    required List<RelatedSpec> shelves,
    required bool wide,
    required Widget header,
  }) {
    final EntityDetail d = widget.detail;
    if (d is! StudioEntity) return header;
    final AppLocalizations l = AppLocalizations.of(context);
    // The header's own gutters, so the block lines up with its text.
    final double gutter = wide
        ? StashTokens.gutterRoomy
        : StashTokens.gutterCompact;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        header,
        EntityAboutBlock(
          key: _aboutBlock,
          summary: studioAboutSummary(l, d),
          open: open,
          onToggle: noChips ? null : _toggleAbout,
          gutter: gutter,
          wide: wide,
          children: open
              ? <Widget>[
                  // With no chip row the switch has no grid to sit over.
                  if (noChips && widget.hasChildren)
                    EntityIncludeChildrenRow(
                      label: l.entityIncludeSubStudios,
                      value: widget.includeChildren,
                      gutter: gutter,
                      // Child content may bring chips; the block stays
                      // open under the finger (Q2d A is only the opening).
                      onChanged: (bool v) {
                        setState(() => _aboutOpen = true);
                        widget.onIncludeChildren?.call(v);
                      },
                    ),
                  ...widget.about(shelves, gutter),
                ]
              : const <Widget>[],
        ),
      ],
    );
  }
}

/// The chip bar as a pinned sliver header, on the page colour.
class _ChipBarDelegate extends SliverPersistentHeaderDelegate {
  _ChipBarDelegate({required this.height, required this.child});

  final double height;
  final Widget child;

  @override
  double get minExtent => height;

  @override
  double get maxExtent => height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlaps) =>
      SizedBox.expand(child: child);

  @override
  bool shouldRebuild(_ChipBarDelegate old) =>
      old.height != height || old.child != child;
}

/// The kind of [d] is shown as a channel page (markers keep their own).
bool isChannelKind(BrowseKind kind) =>
    kind == BrowseKind.performer ||
    kind == BrowseKind.studio ||
    kind == BrowseKind.tag ||
    kind == BrowseKind.group;
