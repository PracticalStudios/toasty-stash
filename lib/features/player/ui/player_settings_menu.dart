/// The player settings window (D58.8 / D60.3, `mockups/decisions/
/// round3.html` section 3): the gear opens a small window anchored just
/// under it (the shared [AnchoredWindowHost]) instead of a bottom sheet —
/// the video stays in view, as on YouTube.
///
/// * The first list: Quality ›, Playback speed ›, Captions ›, Loop (a
///   switch) and More › (audio track, video scale, caption style, stats
///   for nerds). Each row shows its current value.
/// * A row with › slides its list in inside the same window, with a back
///   chevron and the list's name on top; the window resizes to it (capped
///   at ~60 % of the screen, scrolling inside).
/// * Picking a value applies it and closes the window (YouTube); switches
///   stay open. A tap outside or back closes it (D47).
/// * Rows are 48 dp or taller and read their value to TalkBack; under
///   reduced motion lists swap without sliding.
library;

import 'dart:async';

import 'package:flutter/material.dart';

import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';

/// Sizes of the settings window.
abstract final class PlayerMenuLook {
  /// Widest the window gets (YouTube's settings popup is about this wide).
  static const double maxWidth = 300;

  /// The line under a list's back row.
  static const double divider = 1;

  /// A row's current value takes at most this much of the row.
  static const double detailMaxWidth = 116;

  /// Leading icon of a row.
  static const double icon = 20;

  /// A list slides in over this long (instant under reduced motion).
  static const Duration slide = Duration(milliseconds: 220);

  /// Share of the width a list slides in from.
  static const double slideFrom = 0.25;

  static const String windowKey = 'player-settings-window';
  static const String barrierKey = 'player-window-scrim';
  static const ValueKey<String> backKey = ValueKey<String>(
    'player-settings-back',
  );
  static const ValueKey<String> scrollKey = ValueKey<String>(
    'player-settings-scroll',
  );
}

enum _ItemKind { link, navigate, toggle, option, heading }

/// One row of the settings window.
class PlayerMenuItem {
  /// A row that opens [page] inside the window (›).
  PlayerMenuItem.link({
    required this.id,
    required this.label,
    required PlayerMenuPage Function() this.page,
    this.detail,
    this.icon,
  }) : _kind = _ItemKind.link,
       on = false,
       selected = false,
       onTap = null;

  /// A row that leaves the window for a page outside it ([onTap] closes
  /// the window and opens it, like an option but with a ›).
  PlayerMenuItem.navigate({
    required this.id,
    required this.label,
    required VoidCallback this.onTap,
    this.icon,
  }) : _kind = _ItemKind.navigate,
       detail = null,
       on = false,
       selected = false,
       page = null;

  /// A switch row; the window stays open.
  PlayerMenuItem.toggle({
    required this.id,
    required this.label,
    required this.on,
    required VoidCallback this.onTap,
    this.icon,
  }) : _kind = _ItemKind.toggle,
       detail = null,
       selected = false,
       page = null;

  /// A value to pick; picking applies it and closes the window.
  PlayerMenuItem.option({
    required this.id,
    required this.label,
    required VoidCallback this.onTap,
    this.selected = false,
    this.detail,
  }) : _kind = _ItemKind.option,
       icon = null,
       on = false,
       page = null;

  /// A small section label.
  PlayerMenuItem.heading(this.label)
    : _kind = _ItemKind.heading,
      id = '',
      icon = null,
      detail = null,
      on = false,
      selected = false,
      onTap = null,
      page = null;

  final _ItemKind _kind;

  /// Key suffix: the row is `player-option-<id>`.
  final String id;
  final String label;
  final String? detail;
  final IconData? icon;
  final bool on;
  final bool selected;
  final VoidCallback? onTap;
  final PlayerMenuPage Function()? page;
}

/// A list shown in the window.
class PlayerMenuPage {
  const PlayerMenuPage({
    required this.id,
    required this.title,
    required this.items,
    this.header,
    this.emptyMessage,
  });

  /// Stable name of the list (`root`, `quality`, `speed`…).
  final String id;
  final String title;

  /// The rows, read each time the window builds (so values stay current);
  /// a list that has to be fetched (audio and video tracks) returns a
  /// future and is read once when it opens.
  final FutureOr<List<PlayerMenuItem>> Function() items;

  /// Pinned above the rows (the speed stepper).
  final Widget? header;

  /// Shown when there are no rows.
  final String? emptyMessage;
}

/// The window's content: [root], and the lists opened from it.
class PlayerSettingsMenu extends StatefulWidget {
  const PlayerSettingsMenu({
    super.key,
    required this.root,
    required this.onClose,
  });

  final PlayerMenuPage root;
  final VoidCallback onClose;

  @override
  State<PlayerSettingsMenu> createState() => _PlayerSettingsMenuState();
}

class _Open {
  _Open(this.page);
  final PlayerMenuPage page;

  /// The fetched rows of a list read once (null for a live list).
  Future<List<PlayerMenuItem>>? fetched;
}

class _PlayerSettingsMenuState extends State<PlayerSettingsMenu> {
  /// Lists opened below the root, innermost last.
  final List<_Open> _stack = <_Open>[];
  bool _forward = true;

  void _push(PlayerMenuPage page) => setState(() {
    _forward = true;
    _stack.add(_Open(page));
  });

  void _pop() => setState(() {
    _forward = false;
    _stack.removeLast();
  });

  @override
  void didUpdateWidget(PlayerSettingsMenu old) {
    super.didUpdateWidget(old);
    if (old.root.id != widget.root.id) _stack.clear();
  }

  @override
  Widget build(BuildContext context) {
    final PlayerMenuPage page = _stack.isEmpty ? widget.root : _stack.last.page;
    final bool reduced = StashMotion.reduced(context);
    final Duration d = StashMotion.of(context, PlayerMenuLook.slide);
    final Widget body = KeyedSubtree(
      key: ValueKey<String>('player-settings-page-${_stack.length}-${page.id}'),
      child: _page(context, page),
    );
    if (reduced) return body;
    return AnimatedSize(
      duration: d,
      curve: StashTokens.easeSheet,
      alignment: Alignment.topCenter,
      child: AnimatedSwitcher(
        duration: d,
        switchInCurve: StashTokens.easeSheet,
        switchOutCurve: StashTokens.easeOut,
        layoutBuilder: (Widget? current, List<Widget> previous) => Stack(
          alignment: Alignment.topCenter,
          children: <Widget>[
            for (final Widget w in previous) Positioned.fill(child: w),
            ?current,
          ],
        ),
        transitionBuilder: (Widget child, Animation<double> a) {
          // The new list comes in from the end (forward) or the start
          // (back); the old one leaves the other way.
          final bool incoming = child.key == body.key;
          final double from =
              PlayerMenuLook.slideFrom * ((_forward == incoming) ? 1 : -1);
          return FadeTransition(
            opacity: a,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: Offset(from, 0),
                end: Offset.zero,
              ).animate(a),
              child: child,
            ),
          );
        },
        child: body,
      ),
    );
  }

  Widget _page(BuildContext context, PlayerMenuPage page) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final _Open? open = _stack.isEmpty ? null : _stack.last;
    final FutureOr<List<PlayerMenuItem>> rows = open?.fetched ?? page.items();
    if (rows is Future<List<PlayerMenuItem>>) open?.fetched ??= rows;
    final Widget list = rows is List<PlayerMenuItem>
        ? _rows(context, page, rows)
        : FutureBuilder<List<PlayerMenuItem>>(
            future: rows,
            builder:
                (BuildContext context, AsyncSnapshot<List<PlayerMenuItem>> s) =>
                    s.hasData
                    ? _rows(context, page, s.data!)
                    : const Padding(
                        padding: EdgeInsets.all(StashTokens.space4),
                        child: Center(child: StashSpinner()),
                      ),
          );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (open != null) ...<Widget>[
          Padding(
            padding: const EdgeInsets.only(top: StashTokens.space1),
            child: AnchoredWindowRow(
              key: PlayerMenuLook.backKey,
              onTap: _pop,
              semanticLabel: l.playerSettingsBack(page.title),
              child: Row(
                children: <Widget>[
                  Icon(
                    Icons.chevron_left_rounded,
                    size: StashTokens.iconMd,
                    color: p.textPrimary,
                  ),
                  const SizedBox(width: StashTokens.space1),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        page.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleSmall
                            ?.copyWith(color: p.textPrimary),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Divider(
            height: PlayerMenuLook.divider,
            thickness: PlayerMenuLook.divider,
            color: p.outlineVariant,
          ),
        ],
        ?page.header,
        Flexible(child: list),
      ],
    );
  }

  Widget _rows(
    BuildContext context,
    PlayerMenuPage page,
    List<PlayerMenuItem> items,
  ) {
    if (items.isEmpty) {
      final StashPalette p = StashPalette.of(context);
      return Padding(
        padding: const EdgeInsets.all(StashTokens.space4),
        child: Text(
          page.emptyMessage ?? '',
          key: const ValueKey<String>('player-options-empty'),
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: p.textMuted),
        ),
      );
    }
    return AnchoredWindowFrame(
      scrollKey: PlayerMenuLook.scrollKey,
      children: <Widget>[for (final PlayerMenuItem i in items) _row(i)],
    );
  }

  Widget _row(PlayerMenuItem i) {
    if (i._kind == _ItemKind.heading) return AnchoredWindowSection(i.label);
    return _MenuRow(
      key: ValueKey<String>('player-option-${i.id}'),
      item: i,
      onTap: switch (i._kind) {
        _ItemKind.link => () => _push(i.page!()),
        _ItemKind.navigate => i.onTap!,
        _ItemKind.toggle => i.onTap!,
        _ => () {
          i.onTap!();
          widget.onClose();
        },
      },
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({super.key, required this.item, required this.onTap});

  final PlayerMenuItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    final PlayerMenuItem i = item;
    final bool chevron =
        i._kind == _ItemKind.link || i._kind == _ItemKind.navigate;
    final bool toggle = i._kind == _ItemKind.toggle;
    return AnchoredWindowRow(
      onTap: onTap,
      selected: i.selected,
      toggled: toggle ? i.on : null,
      showCheck: i.selected,
      semanticLabel: i.detail == null ? i.label : '${i.label}, ${i.detail}',
      child: Row(
        children: <Widget>[
          if (i.icon != null) ...<Widget>[
            Icon(i.icon, size: PlayerMenuLook.icon, color: p.textPrimary),
            const SizedBox(width: StashTokens.space3),
          ],
          Expanded(
            child: Text(
              i.label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: t.bodyMedium?.copyWith(
                color: p.textPrimary,
                fontWeight: i.selected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
          if (i.detail != null)
            ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: PlayerMenuLook.detailMaxWidth,
              ),
              child: Padding(
                padding: const EdgeInsetsDirectional.only(
                  start: StashTokens.space2,
                ),
                child: Text(
                  i.detail!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: t.bodySmall?.copyWith(color: p.textMuted),
                ),
              ),
            ),
          if (chevron)
            Icon(
              Icons.chevron_right_rounded,
              size: PlayerMenuLook.icon,
              color: p.textMuted,
            ),
          if (toggle)
            ExcludeSemantics(
              child: Switch(
                key: ValueKey<String>('player-switch-${i.id}'),
                value: i.on,
                onChanged: (_) => onTap(),
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
        ],
      ),
    );
  }
}
