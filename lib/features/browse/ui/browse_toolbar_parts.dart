// The Browse header's kind picker, kind sheet, pills and More menu; split out
// of browse_toolbar.dart by job (B2-10).
part of 'browse_toolbar.dart';

/// The kind picker's words: the kind's name and its count ("60", "9 of
/// 60" when filtered).
@immutable
class _KindPickerText {
  const _KindPickerText(this.title, this.count);

  static _KindPickerText of(
    WidgetRef ref,
    AppLocalizations l,
    BrowseListId list,
  ) {
    final BrowseKind kind = list.kind;
    final int? count = ref.watch(
      browseListProvider(list).select((BrowseListState s) => s.count),
    );
    final bool filtered = ref.watch(
      browseListProvider(list).select((BrowseListState s) => s.query.hasActive),
    );
    final int? total = filtered ? watchLibraryKindTotal(ref, kind) : null;
    return _KindPickerText(
      BrowseStrings.kindPlural(l, kind),
      count == null
          ? null
          : (total != null && total != count)
          ? l.browseCountOf(
              BrowseStrings.number(l, count),
              BrowseStrings.number(l, total),
            )
          : BrowseStrings.number(l, count),
    );
  }

  final String title;
  final String? count;

  static TextStyle? titleStyle(BuildContext context) =>
      Theme.of(context).textTheme.titleMedium
          ?.copyWith(fontWeight: FontWeight.w600);

  static TextStyle? countStyle(BuildContext context) =>
      Theme.of(context).textTheme.bodyMedium;

  /// The count under the name (two-line picker).
  static TextStyle? stackedCountStyle(BuildContext context) =>
      Theme.of(context).textTheme.bodySmall;

  /// Start and end padding plus the chevron.
  static const double chrome = 8 + 4 + StashTokens.iconSm;

  /// The dot between the name and the count ("Scenes · 60", D80.2).
  static const String separator = '·';

  double titleTextWidth(BuildContext context) =>
      _textWidth(context, title, titleStyle(context));

  double countTextWidth(BuildContext context) {
    final String? c = count;
    return c == null ? 0 : _textWidth(context, c, countStyle(context));
  }

  /// Width with the name, the dot and the count on one line, whole.
  double naturalWidth(BuildContext context) =>
      chrome +
      titleTextWidth(context) +
      (count == null
          ? 0
          : 2 * StashTokens.space2 +
                _textWidth(context, separator, countStyle(context)) +
                countTextWidth(context));

  /// Width with the count on a line under the name.
  double stackedWidth(BuildContext context) {
    final String? c = count;
    if (c == null) return naturalWidth(context);
    return chrome -
        StashTokens.iconSm +
        math.max(
          titleTextWidth(context),
          _textWidth(context, c, stackedCountStyle(context)) +
              StashTokens.iconSm,
        );
  }

  /// How the picker shows its words in [maxWidth]; see [_KindPicker].
  _PickerLayout layoutFor(BuildContext context, double maxWidth) {
    if (count == null) return _PickerLayout.titleOnly;
    if (naturalWidth(context) <= maxWidth + 0.5) return _PickerLayout.inline;
    return _PickerLayout.stacked;
  }
}

/// The kind picker's arrangements, from roomiest to tightest.
enum _PickerLayout {
  /// "Name · count" on one line, whole.
  inline,

  /// The count (and chevron) on a line under the name.
  stacked,

  /// The name only (no count yet).
  titleOnly,
}

/// Kind picker (the start of the header): the current kind's name and
/// count ("Scenes · 60", "Scenes · 9 of 60" when filtered) and a chevron.
/// Short of room the count goes on a line under the name; the name itself
/// is never shortened (D80.2) and wraps only when even its own line is too
/// narrow (extreme text sizes). Opens a sheet listing the eight kinds with
/// totals.
class _KindPicker extends StatelessWidget {
  const _KindPicker({
    required this.kind,
    required this.text,
    required this.onKind,
    this.stack = false,
    this.trim = false,
  });

  /// The count goes under the name though it would fit beside it here.
  final bool stack;

  /// No end padding.
  final bool trim;
  final BrowseKind kind;
  final _KindPickerText text;
  final ValueChanged<BrowseKind> onKind;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final String? countText = text.count;
    const BorderRadius radius = BorderRadius.all(
      Radius.circular(StashTokens.radiusMd),
    );
    return StashPressable(
      key: const ValueKey<String>('browse-kind-picker'),
      onTap: () => showKindSheet(context, current: kind, onKind: onKind),
      semanticLabel: countText == null
          ? text.title
          : l.browseTileSemantic(text.title, countText),
      semanticHint: l.browseKindPickerHint,
      borderRadius: radius,
      pressScale: StashTokens.pressScaleRow,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: StashTokens.minTouchTarget,
        ),
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints c) {
            final _PickerLayout layout = stack && countText != null
                ? _PickerLayout.stacked
                : text.layoutFor(context, c.maxWidth);
            final Widget title = Text(
              text.title,
              key: const ValueKey<String>('browse-kind-name'),
              softWrap: layout != _PickerLayout.inline,
              style: _KindPickerText.titleStyle(context),
            );
            Widget muted(String s, TextStyle? style, {Key? key}) => Text(
              s,
              key: key,
              maxLines: 1,
              style: style?.copyWith(color: p.textMuted),
            );
            final Widget chevron = Icon(
              Icons.expand_more_rounded,
              size: StashTokens.iconSm,
              color: p.textMuted,
            );
            const Key countKey = ValueKey<String>('browse-count');
            return Padding(
              padding: EdgeInsetsDirectional.fromSTEB(8, 4, trim ? 0 : 4, 4),
              child: switch (layout) {
                _PickerLayout.inline => Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    title,
                    const SizedBox(width: StashTokens.space2),
                    muted(
                      _KindPickerText.separator,
                      _KindPickerText.countStyle(context),
                    ),
                    const SizedBox(width: StashTokens.space2),
                    muted(
                      countText!,
                      _KindPickerText.countStyle(context),
                      key: countKey,
                    ),
                    chevron,
                  ],
                ),
                _PickerLayout.stacked => Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    title,
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Flexible(
                          child: muted(
                            countText!,
                            _KindPickerText.stackedCountStyle(context),
                            key: countKey,
                          ),
                        ),
                        chevron,
                      ],
                    ),
                  ],
                ),
                _PickerLayout.titleOnly => Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Flexible(child: title),
                    chevron,
                  ],
                ),
              },
            );
          },
        ),
      ),
    );
  }
}

/// Sheet listing the eight kinds with their totals; the current one is
/// marked. Picking another calls [onKind].
Future<void> showKindSheet(
  BuildContext context, {
  required BrowseKind current,
  required ValueChanged<BrowseKind> onKind,
}) {
  final AppLocalizations l = AppLocalizations.of(context);
  return showBrowseSheet<void>(
    context,
    title: l.browseEntityNavLabel,
    body: (BuildContext c) => _KindSheetBody(
      current: current,
      onPick: (BrowseKind k) {
        Navigator.of(c).pop();
        if (k != current) onKind(k);
      },
    ),
  );
}

class _KindSheetBody extends ConsumerWidget {
  const _KindSheetBody({required this.current, required this.onPick});
  final BrowseKind current;
  final ValueChanged<BrowseKind> onPick;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (final BrowseKind k in BrowseKind.values)
            BrowseOptionRow(
              key: ValueKey<String>('kind-option-${k.segment}'),
              label: BrowseStrings.kindPlural(l, k),
              selected: k == current,
              onTap: () => onPick(k),
              trailing: switch (watchLibraryKindTotal(ref, k)) {
                final int n => Text(
                  BrowseStrings.number(l, n),
                  key: ValueKey<String>('kind-count-${k.segment}'),
                  style: TextStyle(color: p.textMuted),
                ),
                null => null,
              },
            ),
          const SizedBox(height: StashTokens.space4),
        ],
      ),
    );
  }
}

/// Toolbar pill (prototype `.gt-sort-btn`): icon + label + chevron, the
/// icon buttons' height and corner radius, 48 dp target.
class _Pill extends StatelessWidget {
  const _Pill({
    super.key,
    required this.icon,
    required this.label,
    required this.semanticLabel,
    required this.onTap,
    this.descending,
  });

  final IconData icon;
  final String label;

  /// Sort direction shown as an arrow icon after the label (null: none).
  final bool? descending;
  final String semanticLabel;
  final VoidCallback onTap;

  // Prototype `.gt-sort-btn`: padding 0 9 0 11, gap 5, whole pill at most
  // 128 wide, label 12/600; height as the icon buttons beside it.
  static const double _padStart = 11;
  static const double _padEnd = 9;
  static const double _gap = 5;
  static const double _maxWidth = 128;
  static const double _arrowSize = 12;

  static TextStyle? _labelStyle(BuildContext context) =>
      Theme.of(context).textTheme.labelSmall
          ?.copyWith(fontSize: 12, fontWeight: FontWeight.w600);

  /// The pill's width showing [label] whole (at most [_maxWidth]).
  static double naturalWidth(
    BuildContext context,
    String label, {
    bool hasDirection = false,
  }) {
    final double w =
        _padStart +
        StashTokens.iconSm +
        _gap +
        _textWidth(context, label, _labelStyle(context)) +
        (hasDirection ? _arrowSize + 2 : 0) +
        _gap +
        StashTokens.iconXs +
        _padEnd;
    return w > _maxWidth ? _maxWidth : w;
  }

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    const BorderRadius radius = BorderRadius.all(
      Radius.circular(StashTokens.radiusLg),
    );
    return StashPressable(
      onTap: onTap,
      semanticLabel: semanticLabel,
      borderRadius: radius,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: StashTokens.minTouchTarget,
        ),
        child: Center(
          widthFactor: 1,
          child: DecoratedBox(
            decoration: BoxDecoration(color: p.fill, borderRadius: radius),
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                _padStart,
                0,
                _padEnd,
                0,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: BrowseHeaderBar.controlHeight,
                  maxWidth: _maxWidth - _padStart - _padEnd,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(icon, size: StashTokens.iconSm),
                    const SizedBox(width: _gap),
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: _labelStyle(context),
                      ),
                    ),
                    if (descending != null) ...<Widget>[
                      const SizedBox(width: 2),
                      // Decorative (D240): the pill label already names the
                      // direction, so speech skips the arrow.
                      ExcludeSemantics(
                        child: Icon(
                          descending!
                              ? Icons.arrow_downward
                              : Icons.arrow_upward,
                          key: ValueKey<String>(
                            descending! ? 'sort-arrow-desc' : 'sort-arrow-asc',
                          ),
                          size: _arrowSize,
                        ),
                      ),
                    ],
                    const SizedBox(width: _gap),
                    Icon(
                      Icons.expand_more_rounded,
                      size: StashTokens.iconXs,
                      color: p.textMuted,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "More" menu (O-F15, D80.2): select (C10 selection mode), "New
/// performer" (etc.) for kinds that can be created (C14), the header
/// controls that did not fit (Play all, Reshuffle), the folders sidebar
/// (C8, when offered) and refresh. Searching the whole library (P4.2) is
/// the search suggestions' last row since D140 Q3 B. Sort, direction
/// and view live in the header's View & sort sheet (D140 Q1 B); saved
/// filters open from the Filter window (D140 Q2 A). The list reloads
/// when an item of its kind is created or deleted anywhere in the app.
class _MoreMenu extends ConsumerWidget {
  const _MoreMenu({required this.list, required this.overflow, this.onFolders});
  final BrowseListId list;
  final List<BrowseHeaderAction> overflow;
  final VoidCallback? onFolders;

  static const String _actionPrefix = 'action:';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    listenForListEdits(
      ref,
      kind: list.kind,
      onChange: () => ref.read(browseListProvider(list).notifier).refresh(),
    );
    final bool creatable = browseKindCreatable(list.kind);
    PopupMenuItem<String> item(
      String key,
      String value,
      IconData icon,
      String label, {
      bool enabled = true,
    }) => PopupMenuItem<String>(
      key: ValueKey<String>(key),
      value: value,
      enabled: enabled,
      child: ListTile(leading: Icon(icon), title: Text(label)),
    );
    return SizedBox(
      width: BrowseHeaderPlan.target,
      child: PopupMenuButton<String>(
        key: const ValueKey<String>('browse-more'),
        tooltip: l.browseMoreButton,
        // Same glyph size as the icon buttons beside it.
        iconSize: StashTokens.iconSm,
        icon: const Icon(Icons.more_vert_rounded),
        onSelected: (String v) {
          final BrowseController ctl = ref.read(
            browseListProvider(list).notifier,
          );
          if (v.startsWith(_actionPrefix)) {
            final String id = v.substring(_actionPrefix.length);
            for (final BrowseHeaderAction a in overflow) {
              if (a.id == id) a.onPressed?.call();
            }
            return;
          }
          switch (v) {
            case 'refresh':
              ctl.refresh();
            case 'new':
              openItemCreator(context, list.kind);
            case 'select':
              ref.read(browseSelectionProvider(list).notifier).enter();
            case 'folders':
              onFolders?.call();
          }
        },
        itemBuilder: (BuildContext c) => <PopupMenuEntry<String>>[
          // Long-press opens details (O-F7), so selection starts here (C10).
          item(
            'browse-menu-select',
            'select',
            Icons.check_box_outlined,
            l.browseMenuSelect,
          ),
          if (creatable)
            item(
              'browse-menu-new',
              'new',
              Icons.add_rounded,
              newItemLabel(l, list.kind),
            ),
          for (final BrowseHeaderAction a in overflow)
            item(
              'browse-menu-${a.id}',
              '$_actionPrefix${a.id}',
              (a.selected ?? false) && a.selectedIcon != null
                  ? a.selectedIcon!
                  : a.icon,
              a.label,
              enabled: a.onPressed != null,
            ),
          if (onFolders != null)
            item(
              'browse-menu-folders',
              'folders',
              Icons.folder_outlined,
              l.browseMenuFolders,
            ),
          item(
            'browse-menu-refresh',
            'refresh',
            Icons.refresh_rounded,
            l.browseMenuRefresh,
          ),
        ],
      ),
    );
  }
}

/// Row 2 of the two-row header: [BrowseHeaderBar.controlsHeight] tall,
/// the page's background, a hairline under it.
class _ControlsRow extends StatelessWidget {
  const _ControlsRow({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: Theme.of(context).scaffoldBackgroundColor,
      border: Border(
        bottom: BorderSide(color: StashPalette.of(context).outlineVariant),
      ),
    ),
    child: SafeArea(
      top: false,
      bottom: false,
      child: Padding(
        key: BrowseHeaderBar.controlsKey,
        padding: BrowseHeaderBar.controlsPadding,
        child: SizedBox(height: BrowseHeaderBar.controlsHeight, child: child),
      ),
    ),
  );
}

/// Slides [child] up out of sight (under row 1) by the shell bars' hidden
/// fraction, so row 2 hides and returns with the auto-hiding bottom bar
/// (D36.1 values; reduced motion jumps, as the bar does). Shown while
/// [pinned] or while the bars do not auto-hide (a sheet, menu or dialog
/// is up, a screen reader is on, no shell).
class _AutoHideRow extends StatelessWidget {
  const _AutoHideRow({required this.pinned, required this.child});

  final bool pinned;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ShellBars? bars = ShellBars.maybeOf(context);
    final bool on = bars != null && bars.active && !pinned;
    return ClipRect(
      child: AnimatedBuilder(
        animation: on ? bars.controller.hidden : kAlwaysDismissedAnimation,
        child: child,
        builder: (BuildContext context, Widget? child) {
          final double hidden = on
              ? bars.controller.hidden.value.clamp(0.0, 1.0)
              : 0;
          // Fully hidden: out of reach of taps and the screen reader.
          return IgnorePointer(
            ignoring: hidden >= 0.999,
            child: ExcludeSemantics(
              excluding: hidden >= 0.999,
              child: FractionalTranslation(
                translation: Offset(0, -hidden),
                child: child,
              ),
            ),
          );
        },
      ),
    );
  }
}
