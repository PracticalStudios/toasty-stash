/// Browse's Condition field for the Reels Filter window (D253; mockup
/// `mockups/decisions/reels-filter-prototype.html`, `.dd` and `.menu`):
/// the label "Condition" over the value with the drop arrow, underlined,
/// and its menu, which floats over the window's content right under the
/// field, as the prototype draws it.
///
/// The menu cannot be a route (Browse's dropdown): the window sits in the
/// root overlay, so a route's menu would draw under it. The window holds
/// a [ReelsWindowMenuLayer] instead, a layer over its content in which
/// the menu follows its field (a [LayerLink]) and a tap outside the menu
/// closes it. Without the layer (an editor shown alone) the menu opens in
/// place under the field.
library;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart' show SchedulerBinding, SchedulerPhase;

import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import 'reels_windows.dart' show ReelsTapGuardState;

/// Height of a menu row: the 48 dp touch target (rows were drawn 44 dp
/// inside it, and the room was counted at 44, so a grown window cut the
/// last 4 dp).
const double _rowHeight = 48;

/// One menu open in the window: where it hangs and what it shows.
class _OpenMenu {
  const _OpenMenu(this.owner, this.link, this.width, this.builder);

  final Object owner;
  final LayerLink link;
  final double width;
  final WidgetBuilder builder;
}

/// The window's menu layer: its content, and over it the open menu.
class ReelsWindowMenuLayer extends StatefulWidget {
  const ReelsWindowMenuLayer({super.key, required this.child});

  final Widget child;

  @override
  State<ReelsWindowMenuLayer> createState() => ReelsWindowMenuLayerState();
}

class ReelsWindowMenuLayerState extends State<ReelsWindowMenuLayer> {
  _OpenMenu? _menu;

  /// The owner of the open menu (fields redraw their arrow from it).
  final ValueNotifier<Object?> openOwner = ValueNotifier<Object?>(null);

  @override
  void dispose() {
    openOwner.dispose();
    super.dispose();
  }

  /// The layer of the window [context] sits in, or null.
  static ReelsWindowMenuLayerState? of(BuildContext context) =>
      context.findAncestorStateOfType<ReelsWindowMenuLayerState>();

  bool isOpenFor(Object owner) => _menu?.owner == owner;

  /// A menu is open.
  bool get hasOpen => _menu != null;

  /// Room added under the content while a menu that would reach past
  /// the window's bottom is open (a short view: the window grows so the
  /// whole menu shows).
  double _room = 0;

  /// Opens [b] under [field] (a box inside this layer), [height] tall.
  void open(
    Object owner,
    LayerLink link,
    RenderBox field,
    double width,
    double height,
    WidgetBuilder b,
  ) {
    final RenderObject? self = context.findRenderObject();
    double room = 0;
    if (self is RenderBox && self.hasSize) {
      final double bottom = field
          .localToGlobal(Offset(0, field.size.height), ancestor: self)
          .dy;
      room = (bottom + height + 8 - self.size.height).clamp(0, height + 8);
    }
    setState(() {
      _menu = _OpenMenu(owner, link, width, b);
      _room = room;
    });
    openOwner.value = owner;
  }

  /// Closes the menu (only [owner]'s, when given).
  void close([Object? owner]) {
    if (_menu == null || (owner != null && _menu!.owner != owner)) return;
    if (!mounted) return;
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      // Asked during a build (a field leaving with its view, or the
      // window closing): the menu goes now, the redraw after the frame,
      // and only while this layer is still there.
      _menu = null;
      _room = 0;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        setState(() {});
        openOwner.value = null;
      });
      return;
    }
    setState(() {
      _menu = null;
      _room = 0;
    });
    openOwner.value = null;
  }

  /// The owner's menu changed (its value): draw it again.
  void refresh() {
    if (_menu != null && mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final _OpenMenu? m = _menu;
    return Stack(
      children: <Widget>[
        Padding(
          padding: EdgeInsets.only(bottom: _room),
          child: widget.child,
        ),
        if (m != null) ...<Widget>[
          // A tap outside the menu closes it and does nothing else.
          Positioned.fill(
            child: GestureDetector(
              key: const ValueKey<String>('reels-condition-barrier'),
              behavior: HitTestBehavior.opaque,
              onTap: close,
              excludeFromSemantics: true,
            ),
          ),
          Positioned(
            left: 0,
            top: 0,
            child: CompositedTransformFollower(
              link: m.link,
              showWhenUnlinked: false,
              targetAnchor: Alignment.bottomLeft,
              child: SizedBox(width: m.width, child: m.builder(context)),
            ),
          ),
        ],
      ],
    );
  }
}

/// Browse's Condition field (`criterion_editor.dart`).
class ReelsConditionField<T> extends StatefulWidget {
  const ReelsConditionField({
    super.key,
    required this.value,
    required this.values,
    required this.label,
    required this.onChanged,
  });

  final T value;
  final List<T> values;
  final String Function(T value) label;
  final ValueChanged<T> onChanged;

  @override
  State<ReelsConditionField<T>> createState() => _ReelsConditionFieldState<T>();
}

class _ReelsConditionFieldState<T> extends State<ReelsConditionField<T>> {
  final LayerLink _link = LayerLink();
  final GlobalKey _fieldKey = GlobalKey();

  /// Open in place (no window layer).
  bool _inline = false;
  ReelsWindowMenuLayerState? _layer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _layer = ReelsWindowMenuLayerState.of(context);
  }

  @override
  void didUpdateWidget(ReelsConditionField<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) _layer?.refresh();
  }

  @override
  void deactivate() {
    _layer?.close(this);
    super.deactivate();
  }

  bool get _open => _inline || (_layer?.isOpenFor(this) ?? false);

  /// A tap that is part of a multi-finger gesture (the window's tap
  /// guard) changes nothing.
  bool get _multiTouch =>
      context.findAncestorStateOfType<ReelsTapGuardState>()?.multiTouch ??
      false;

  void _toggle() {
    if (_multiTouch) return;
    final ReelsWindowMenuLayerState? layer = _layer;
    if (layer == null) {
      setState(() => _inline = !_inline);
      return;
    }
    if (layer.isOpenFor(this)) {
      layer.close(this);
    } else {
      final RenderObject? field = _fieldKey.currentContext?.findRenderObject();
      if (field is! RenderBox) return;
      // The menu sits under the underline, as wide as the field.
      layer.open(
        this,
        _link,
        field,
        field.size.width,
        widget.values.length * _rowHeight + 16,
        _menu,
      );
    }
    setState(() {});
  }

  void _pick(T v) {
    if (_multiTouch) return;
    _layer?.close(this);
    setState(() => _inline = false);
    if (v != widget.value) widget.onChanged(v);
  }

  Widget _menu(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final ThemeData theme = Theme.of(context);
    return Material(
      key: const ValueKey<String>('reels-condition-menu'),
      color: theme.colorScheme.surfaceContainer,
      elevation: 8,
      borderRadius: BorderRadius.circular(4),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            for (final T v in widget.values)
              StashPressable(
                key: ValueKey<String>('reels-condition-$v'),
                onTap: () => _pick(v),
                semanticLabel: widget.label(v),
                selected: v == widget.value,
                pressScale: 1,
                borderRadius: BorderRadius.zero,
                excludeSemantics: true,
                child: Container(
                  height: _rowHeight,
                  color: v == widget.value ? p.fillStrong : Colors.transparent,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    widget.label(v),
                    style: theme.textTheme.bodyLarge,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final ThemeData theme = Theme.of(context);
    final String current = widget.label(widget.value);
    final ReelsWindowMenuLayerState? layer = _layer;
    if (layer == null) return _field(context, l, p, theme, current);
    return ValueListenableBuilder<Object?>(
      valueListenable: layer.openOwner,
      builder: (BuildContext context, Object? _, Widget? _) =>
          _field(context, l, p, theme, current),
    );
  }

  Widget _field(
    BuildContext context,
    AppLocalizations l,
    StashPalette p,
    ThemeData theme,
    String current,
  ) {
    final bool open = _open;
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 6, 14, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          CompositedTransformTarget(
            key: _fieldKey,
            link: _link,
            child: StashPressable(
              key: const ValueKey<String>('reels-condition-field'),
              onTap: _toggle,
              semanticLabel: '${l.browseEditorModifier}, $current',
              expanded: open,
              pressScale: 1,
              borderRadius: BorderRadius.zero,
              excludeSemantics: true,
              child: Container(
                padding: const EdgeInsets.only(top: 8, bottom: 6),
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: p.outline)),
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(
                            l.browseEditorModifier,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: p.textMuted,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            current,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      open
                          ? Icons.arrow_drop_up_rounded
                          : Icons.arrow_drop_down_rounded,
                      color: p.textPrimary,
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (_inline) _menu(context),
        ],
      ),
    );
  }
}
