/// Windows instead of drawers (D58.10, D60.5): the app has no bottom
/// sheets. What used to slide up from the bottom now opens as one of
/// three kinds:
/// * a short menu or options list — an anchored window hanging from the
///   control that opened it ([AnchoredWindowLook]: 12 dp corners, at most
///   320 dp wide and 60 % of the screen tall, scrolling inside);
/// * a confirmation or a small form — a centred dialog;
/// * long content (filters, pickers, details, editors) — a full page on
///   phones and a side panel at the end edge on tablets (≥ 600 dp wide).
///
/// All of them are routes (menus and dialogs on the nearest navigator, as
/// the sheets were; pages and panels on the root one, over the bottom
/// bar), so back and Esc close them, a tap outside closes the windows, dialogs and panels, focus moves
/// into them, and under reduced motion they appear and go at once (no
/// slide, no scale).
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart' show StashPalette;
import '../../app/theme/tokens.dart';
import '../buttons/stash_icon_button.dart';
import '../foundation/tap_anchor.dart';
import 'anchored_window.dart';

/// What a window holds, which decides how it opens.
enum StashWindowKind {
  /// A short menu or option list: anchored window at its trigger.
  menu,

  /// A confirmation or a small form: centred dialog.
  dialog,

  /// Long content: full page (phone) / side panel (tablet).
  page,
}

/// Where a window actually opened.
enum StashWindowPlace { anchored, dialog, page, panel }

/// Sizes of the non-anchored kinds.
abstract final class StashWindowLook {
  /// From this window width on, long content is a side panel.
  static const double tabletMinWidth = 600;

  /// Side panel: 86 % of the width, at most 420 dp.
  static const double panelFraction = 0.86;
  static const double panelMaxWidth = 420;

  /// Dialog: at most 480 dp wide and 85 % of the height.
  static const double dialogMaxWidth = 480;
  static const double dialogMaxHeightFraction = 0.85;

  /// Page and panel slide in; dialogs fade and scale.
  static const Duration slide = Duration(milliseconds: 280);
  static const Duration fade = Duration(milliseconds: 180);

  /// True when long content opens as a side panel.
  static bool isTablet(Size window) => window.width >= tabletMinWidth;
}

/// Where [kind] opens in a window of [size].
StashWindowPlace stashWindowPlaceFor(StashWindowKind kind, Size size) =>
    switch (kind) {
      StashWindowKind.menu => StashWindowPlace.anchored,
      StashWindowKind.dialog => StashWindowPlace.dialog,
      StashWindowKind.page =>
        StashWindowLook.isTablet(size)
            ? StashWindowPlace.panel
            : StashWindowPlace.page,
    };

/// Marks a window surface and tells its content where it opened (rows
/// inside an anchored window take the window's inset look).
class StashWindow extends StatelessWidget {
  const StashWindow({
    super.key,
    required this.place,
    required this.child,
    this.label,
  });

  final StashWindowPlace place;
  final Widget child;

  /// Screen-reader name of the window.
  final String? label;

  /// Where the window around [context] opened, or null outside windows.
  static StashWindowPlace? placeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_StashWindowScope>()?.place;

  @override
  Widget build(BuildContext context) => _StashWindowScope(
    place: place,
    child: Semantics(
      scopesRoute: true,
      namesRoute: label != null,
      explicitChildNodes: true,
      label: label,
      child: child,
    ),
  );
}

class _StashWindowScope extends InheritedWidget {
  const _StashWindowScope({required this.place, required super.child});

  final StashWindowPlace place;

  @override
  bool updateShouldNotify(_StashWindowScope old) => old.place != place;
}

/// Opens [builder] as a window of [kind] (see the library comment) and
/// completes with what it popped.
///
/// A [StashWindowKind.menu] hangs from [anchor] (its render box), else
/// from the control under the tap that opened it, else from [context]
/// when that is a control rather than a page; with none of those it opens
/// centred. [maxWidth] caps an anchored window (sliders need a little more
/// than a list). [barrierColor] tints outside an anchored window (clear
/// by default, so the page stays in view). With [keepAnchorClear] an
/// anchored window never covers its anchor: it is capped to the room on
/// the roomier side of the anchor and scrolls inside (D60.4) instead of
/// sliding over the control it hangs from.
Future<T?> showStashWindow<T>(
  BuildContext context, {
  required StashWindowKind kind,
  required WidgetBuilder builder,
  String? label,
  BuildContext? anchor,
  double maxWidth = AnchoredWindowLook.maxWidth,
  Color barrierColor = Colors.transparent,
  bool useRootNavigator = false,
  bool keepAnchorClear = false,
}) {
  final StashWindowPlace place = stashWindowPlaceFor(
    kind,
    MediaQuery.sizeOf(context),
  );
  // Menus and dialogs use the nearest navigator, like the sheets they
  // replace (in a shell tab they stay in that tab and the app bar keeps
  // its state); a page or panel covers the whole app, bottom bar too.
  final NavigatorState nav = Navigator.of(
    context,
    rootNavigator:
        useRootNavigator ||
        place == StashWindowPlace.page ||
        place == StashWindowPlace.panel,
  );
  final CapturedThemes themes = InheritedTheme.capture(
    from: context,
    to: nav.context,
  );
  final bool still = MediaQuery.disableAnimationsOf(context);
  final String barrierLabel = MaterialLocalizations.of(context)
      .modalBarrierDismissLabel;
  Widget content(BuildContext c) => StashWindow(
    key: ValueKey<String>('stash-window-${place.name}'),
    place: place,
    label: label,
    child: Builder(builder: builder),
  );
  switch (place) {
    case StashWindowPlace.anchored:
      return nav.push<T>(
        _AnchoredWindowRoute<T>(
          anchor: _inNavigator(nav, _anchorRect(context, anchor)),
          builder: content,
          themes: themes,
          still: still,
          maxWidth: maxWidth,
          keepAnchorClear: keepAnchorClear,
          barrierLabel: barrierLabel,
          barrierColor: barrierColor,
        ),
      );
    case StashWindowPlace.dialog:
      return _push<T>(
        nav,
        themes: themes,
        still: still,
        barrierLabel: barrierLabel,
        barrierColor: StashTokens.overlayScrim,
        duration: StashWindowLook.fade,
        page: (BuildContext c) => _DialogSurface(child: content(c)),
        transition: (Animation<double> a, Widget child) => FadeTransition(
          opacity: a,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.96, end: 1).animate(a),
            child: child,
          ),
        ),
      );
    case StashWindowPlace.page:
      return _push<T>(
        nav,
        themes: themes,
        still: still,
        barrierLabel: barrierLabel,
        barrierColor: Colors.transparent,
        duration: StashWindowLook.slide,
        page: (BuildContext c) => _PageSurface(child: content(c)),
        transition: (Animation<double> a, Widget child) => FadeTransition(
          opacity: a,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.06),
              end: Offset.zero,
            ).animate(a),
            child: child,
          ),
        ),
      );
    case StashWindowPlace.panel:
      return _push<T>(
        nav,
        themes: themes,
        still: still,
        barrierLabel: barrierLabel,
        barrierColor: StashTokens.overlayScrim,
        duration: StashWindowLook.slide,
        page: (BuildContext c) => _PanelSurface(child: content(c)),
        transition: (Animation<double> a, Widget child) => SlideTransition(
          position: Tween<Offset>(
            begin: Offset(
              Directionality.of(nav.context) == TextDirection.rtl ? -1 : 1,
              0,
            ),
            end: Offset.zero,
          ).animate(a),
          child: child,
        ),
      );
  }
}

Future<T?> _push<T>(
  NavigatorState nav, {
  required CapturedThemes themes,
  required bool still,
  required String barrierLabel,
  required Color barrierColor,
  required Duration duration,
  required WidgetBuilder page,
  required Widget Function(Animation<double> a, Widget child) transition,
}) => nav.push<T>(
  RawDialogRoute<T>(
    barrierDismissible: true,
    barrierLabel: barrierLabel,
    barrierColor: barrierColor,
    transitionDuration: still ? Duration.zero : duration,
    pageBuilder: (BuildContext c, Animation<double> a, Animation<double> b) =>
        themes.wrap(Builder(builder: page)),
    transitionBuilder:
        (BuildContext c, Animation<double> a, Animation<double> b, Widget w) =>
            transition(
              CurvedAnimation(
                parent: a,
                curve: StashTokens.easeSheet,
                reverseCurve: StashTokens.easeOut.flipped,
              ),
              w,
            ),
  ),
);

/// [global] in the coordinates of [nav]'s overlay (a tab's navigator
/// need not start at the screen's corner).
Rect? _inNavigator(NavigatorState nav, Rect? global) {
  final RenderObject? box = nav.context.findRenderObject();
  if (global == null || box is! RenderBox || !box.hasSize) return global;
  return global.shift(-box.localToGlobal(Offset.zero));
}

/// The rect an anchored window hangs from: [anchor]'s box, the control
/// under the tap that opened it, or [context]'s box when that is a
/// control (smaller than half the screen each way). Null: centred.
Rect? _anchorRect(BuildContext context, BuildContext? anchor) {
  Rect? boxOf(BuildContext? c) {
    final RenderObject? r = c?.findRenderObject();
    if (r is! RenderBox || !r.attached || !r.hasSize) return null;
    return r.localToGlobal(Offset.zero) & r.size;
  }

  final Rect? explicit = boxOf(anchor);
  if (explicit != null) return explicit;
  final Rect? tapped = StashTapAnchor.lastTarget();
  if (tapped != null) return tapped;
  final Rect? own = boxOf(context);
  final Size screen = MediaQuery.sizeOf(context);
  if (own != null &&
      own.width < screen.width / 2 + 1 &&
      own.height < screen.height / 2) {
    return own;
  }
  return null;
}

class _AnchoredWindowRoute<T> extends PopupRoute<T> {
  _AnchoredWindowRoute({
    required this.anchor,
    required this.builder,
    required this.themes,
    required this.still,
    required this.maxWidth,
    required this.keepAnchorClear,
    required this.barrierLabel,
    required this.barrierColor,
  });

  final Rect? anchor;
  final WidgetBuilder builder;
  final CapturedThemes themes;
  final bool still;
  final double maxWidth;
  final bool keepAnchorClear;

  @override
  final String barrierLabel;

  @override
  final Color barrierColor;

  @override
  bool get barrierDismissible => true;

  @override
  Duration get transitionDuration =>
      still ? Duration.zero : AnchoredWindowLook.open;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    final MediaQueryData mq = MediaQuery.of(context);
    final EdgeInsets room = mq.padding + mq.viewInsets;
    return AnchoredWindowResizeGuard(
      // A rotation moves the anchor away from where the menu opened, so
      // the menu closes rather than hang over unrelated content (OC115).
      onResized: () {
        if (isActive) navigator?.removeRoute(this);
      },
      child: themes.wrap(
        CustomSingleChildLayout(
          delegate: _AnchorLayout(
            anchor: anchor,
            room: room,
            maxWidth: maxWidth,
            dir: Directionality.of(context),
            keepAnchorClear: keepAnchorClear,
          ),
          child: _grow(
            context,
            animation,
            AnchoredWindowSurface(child: Builder(builder: builder)),
          ),
        ),
      ),
    );
  }

  /// The window fades and scales in (0.96 to 1) from the control that
  /// opened it (D91 P6): the middle of the control on the window's near
  /// edge (top when it hangs under the control, bottom when above). The
  /// window's span comes from the same rule the layout uses; above or
  /// below is the control's half of the screen (the window's exact height
  /// is not known yet). The scale is on the window itself, not on the
  /// full-screen layout, so the origin is the window's own.
  Widget _grow(BuildContext context, Animation<double> animation, Widget w) {
    final Animation<double> a = CurvedAnimation(
      parent: animation,
      curve: StashTokens.easeSheet,
      reverseCurve: StashTokens.easeOut.flipped,
    );
    final MediaQueryData mq = MediaQuery.of(context);
    final Rect? at = anchor;
    final Alignment from;
    if (at == null) {
      from = Alignment.center;
    } else {
      final EdgeInsets room = mq.padding + mq.viewInsets;
      final double width = _AnchorLayout.widthFor(
        mq.size.width,
        room,
        maxWidth,
      );
      from = anchoredGrowOrigin(
        button: at,
        windowLeft: _AnchorLayout.leftFor(
          anchor: at,
          screenWidth: mq.size.width,
          room: room,
          width: width,
          dir: Directionality.of(context),
        ),
        windowWidth: width,
        below: at.center.dy < mq.size.height / 2,
      );
    }
    return FadeTransition(
      opacity: a,
      child: ScaleTransition(
        scale: Tween<double>(begin: 0.96, end: 1).animate(a),
        alignment: from,
        child: w,
      ),
    );
  }
}

/// Places the window under its anchor (above it when it only fits there;
/// over it, kept on screen, when it fits on neither side),
/// lined up with the anchor's nearer side edge, always on screen with 8 dp
/// margins, capped at [AnchoredWindowLook.maxHeightFraction] of the screen
/// and the room on the chosen side. No anchor: centred. With
/// [keepAnchorClear] the window is also capped to the room on the roomier
/// side of the anchor (below when that is at least as roomy), so it never
/// slides over the anchor; content past the cap scrolls inside.
class _AnchorLayout extends SingleChildLayoutDelegate {
  _AnchorLayout({
    required this.anchor,
    required this.room,
    required this.maxWidth,
    required this.dir,
    this.keepAnchorClear = false,
  });

  final Rect? anchor;
  final EdgeInsets room;
  final double maxWidth;
  final TextDirection dir;
  final bool keepAnchorClear;

  static const double _m = AnchoredWindowLook.margin;
  static const double _gap = 6;
  static const double _shortCap = 360;

  double _below(Size s) =>
      s.height - room.bottom - _m - (anchor!.bottom + _gap);
  double _above(Size s) => anchor!.top - _gap - room.top - _m;

  /// Width of the window on a screen [screenWidth] wide.
  static double widthFor(
    double screenWidth,
    EdgeInsets room,
    double maxWidth,
  ) => math.max(0, math.min(maxWidth, screenWidth - room.horizontal - _m * 2));

  /// Left edge of the window: lined up with the control's nearer side
  /// edge (menus open inward), kept on screen with the margins.
  static double leftFor({
    required Rect anchor,
    required double screenWidth,
    required EdgeInsets room,
    required double width,
    required TextDirection dir,
  }) {
    final double minX = room.left + _m;
    final double maxX = math.max(minX, screenWidth - room.right - _m - width);
    final bool startHalf = dir == TextDirection.ltr
        ? anchor.center.dx < screenWidth / 2
        : anchor.center.dx > screenWidth / 2;
    final double x = (dir == TextDirection.ltr) == startHalf
        ? anchor.left
        : anchor.right - width;
    return x.clamp(minX, maxX);
  }

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints c) {
    final Size s = c.biggest;
    final double width = widthFor(s.width, room, maxWidth);
    // Capped at 60 % of the screen and the screen minus its margins; when
    // it fits on neither side of the anchor it slides over the anchor
    // rather than scrolling in a sliver (getPositionForChild).
    // Short windows (landscape phones) still get 360 dp, so a short menu
    // is not a scroll box.
    double height = math.min(
      math.max(s.height * AnchoredWindowLook.maxHeightFraction, _shortCap),
      s.height - room.vertical - _m * 2,
    );
    if (keepAnchorClear && anchor != null) {
      height = math.min(height, math.max(_below(s), _above(s)));
    }
    return BoxConstraints(
      minWidth: width,
      maxWidth: width,
      maxHeight: math.max(0, height),
    );
  }

  @override
  Offset getPositionForChild(Size size, Size child) {
    final Rect? a = anchor;
    if (a == null) {
      return Offset(
        (size.width - child.width) / 2,
        (size.height - child.height) / 2,
      );
    }
    // A control in the start half lines the window up with its start
    // edge, one in the end half with its end edge (menus open inward).
    final double x = leftFor(
      anchor: a,
      screenWidth: size.width,
      room: room,
      width: child.width,
      dir: dir,
    );
    final double below = _below(size);
    final double above = _above(size);
    final bool down = child.height <= below || below >= above;
    final double y = down ? a.bottom + _gap : a.top - _gap - child.height;
    final double minY = room.top + _m;
    final double maxY = math.max(
      minY,
      size.height - room.bottom - _m - child.height,
    );
    return Offset(x, y.clamp(minY, maxY));
  }

  @override
  bool shouldRelayout(_AnchorLayout old) =>
      old.anchor != anchor ||
      old.room != room ||
      old.maxWidth != maxWidth ||
      old.dir != dir ||
      old.keepAnchorClear != keepAnchorClear;
}

class _DialogSurface extends StatelessWidget {
  const _DialogSurface({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final Size s = MediaQuery.sizeOf(context);
    final EdgeInsets inset = MediaQuery.viewInsetsOf(context);
    return Padding(
      padding: EdgeInsets.only(bottom: inset.bottom),
      child: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(StashTokens.space4),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: StashWindowLook.dialogMaxWidth,
                maxHeight:
                    (s.height - inset.bottom) *
                    StashWindowLook.dialogMaxHeightFraction,
              ),
              child: Material(
                color: StashPalette.of(context).raised,
                elevation: AnchoredWindowLook.elevation,
                shadowColor: Theme.of(context).colorScheme.shadow,
                clipBehavior: Clip.antiAlias,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(StashTokens.radiusLg),
                ),
                child: Padding(
                  padding: const EdgeInsets.only(top: StashTokens.space4),
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PageSurface extends StatelessWidget {
  const _PageSurface({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => SizedBox.expand(
    child: Material(
      color: StashPalette.of(context).wall,
      child: SafeArea(bottom: false, child: child),
    ),
  );
}

class _PanelSurface extends StatelessWidget {
  const _PanelSurface({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final double width = math.min(
      MediaQuery.sizeOf(context).width * StashWindowLook.panelFraction,
      StashWindowLook.panelMaxWidth,
    );
    return Align(
      alignment: AlignmentDirectional.centerEnd,
      child: SizedBox(
        width: width,
        height: double.infinity,
        child: Material(
          color: StashPalette.of(context).raised,
          elevation: AnchoredWindowLook.elevation,
          shadowColor: Theme.of(context).colorScheme.shadow,
          clipBehavior: Clip.antiAlias,
          borderRadius: const BorderRadiusDirectional.horizontal(
            start: Radius.circular(StashTokens.radiusLg),
          ).resolve(Directionality.of(context)),
          child: SafeArea(
            left: Directionality.of(context) == TextDirection.rtl,
            right: Directionality.of(context) == TextDirection.ltr,
            bottom: false,
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Inside of a window: a header, the [body] and an optional pinned
/// [footer]. On a page or panel the header is a bar with a close button,
/// the title and [trailing], and the body fills the rest; in an anchored
/// window or a dialog it is a compact title row and the window sizes to
/// its content (the body scrolls inside the cap). With [showTitle] false
/// the title is not drawn (it stays the window's screen-reader name).
class StashWindowFrame extends StatelessWidget {
  const StashWindowFrame({
    super.key,
    required this.title,
    required this.body,
    this.footer,
    this.trailing,
    this.showTitle = true,
  });

  final String title;
  final Widget body;
  final Widget? footer;
  final Widget? trailing;
  final bool showTitle;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    final StashWindowPlace place =
        StashWindow.placeOf(context) ?? StashWindowPlace.anchored;
    final bool full =
        place == StashWindowPlace.page || place == StashWindowPlace.panel;
    final bool short =
        MediaQuery.sizeOf(context).height < 480; // landscape phones
    // A title that cannot fit the lines it is given is cut to "…", and at
    // 200 % that half-names the window ("View &…" in a 320 dp page). So at
    // large text the title may take one line more than at 100 %; at 100 %
    // nothing changes, no title in the app comes near its second line.
    final int titleLines = short
        ? 1
        : (MediaQuery.textScalerOf(context).scale(1) > 1.5 ? 3 : 2);
    // Title row never overflows, and never cuts the title to reach that: a
    // Wrap lays each child out at its natural width, up to the whole header,
    // so with room the title and the action share the title's line exactly
    // as the old Row did, and without room (200 % text in a 292 dp window)
    // the action moves to the line under the title while the title keeps
    // the room it needs. OverflowBar was wrong here: it re-lays the
    // overflowing children out in what is left of the row, so the title
    // got a few dp and came out "View &…" (D140 review P2-2).
    final Widget? action = trailing;
    final Widget header = full
        ? Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              StashTokens.space1,
              StashTokens.space1,
              StashTokens.space2,
              StashTokens.space1,
            ),
            child: Row(
              children: <Widget>[
                StashIconButton(
                  key: const ValueKey<String>('stash-window-close'),
                  icon: place == StashWindowPlace.page
                      ? Icons.arrow_back_rounded
                      : Icons.close_rounded,
                  semanticLabel: MaterialLocalizations.of(context)
                      .closeButtonTooltip,
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
                const SizedBox(width: StashTokens.space1),
                Expanded(
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    runSpacing: StashTokens.space1,
                    spacing: 0,
                    children: <Widget>[
                      showTitle
                          ? Semantics(
                              header: true,
                              child: Text(
                                title,
                                // dd-r1 F8: wraps rather than "Edit Brow…".
                                maxLines: titleLines,
                                overflow: TextOverflow.ellipsis,
                                style:
                                    (place == StashWindowPlace.page
                                            ? t.titleLarge
                                            : t.titleMedium)
                                        ?.copyWith(color: p.textPrimary),
                              ),
                            )
                          : const SizedBox.shrink(),
                      ?action,
                    ],
                  ),
                ),
              ],
            ),
          )
        : Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              StashTokens.space4,
              place == StashWindowPlace.anchored ? StashTokens.space3 : 0,
              StashTokens.space3,
              StashTokens.space1,
            ),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              runSpacing: StashTokens.space1,
              spacing: 0,
              children: <Widget>[
                showTitle
                    ? Semantics(
                        header: true,
                        child: Text(
                          title,
                          // dd-r1 F8: wraps rather than "Edit Brow…". An
                          // anchored window's title wraps too: at 200 %
                          // "View & sort" is wider than a 320 dp window.
                          maxLines: titleLines,
                          overflow: TextOverflow.ellipsis,
                          style: place == StashWindowPlace.anchored
                              ? t.titleSmall?.copyWith(
                                  color: p.textMuted,
                                  fontWeight: FontWeight.w600,
                                )
                              : t.titleMedium?.copyWith(color: p.textPrimary),
                        ),
                      )
                    : const SizedBox.shrink(),
                ?action,
              ],
            ),
          );
    final Widget? foot = footer == null
        ? null
        : DecoratedBox(
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: p.outlineVariant)),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: short
                    ? const EdgeInsets.symmetric(
                        horizontal: StashTokens.space3,
                        vertical: StashTokens.space1,
                      )
                    : const EdgeInsets.all(StashTokens.space3),
                child: short
                    ? SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: footer,
                      )
                    : footer,
              ),
            ),
          );
    final EdgeInsets keyboard = full
        ? MediaQuery.viewInsetsOf(context)
        : EdgeInsets.zero;
    return Padding(
      padding: EdgeInsets.only(bottom: keyboard.bottom),
      child: Column(
        mainAxisSize: full ? MainAxisSize.max : MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          header,
          if (full)
            Expanded(
              child: SafeArea(top: false, bottom: foot == null, child: body),
            )
          else
            // Sized to the content up to the window's cap; content that
            // does not fit (landscape phones, large text) scrolls.
            Flexible(
              child: SingleChildScrollView(
                key: const ValueKey<String>('stash-window-scroll'),
                primary: false,
                child: body,
              ),
            ),
          ?foot,
          if (!full && foot == null) const SizedBox(height: StashTokens.space2),
        ],
      ),
    );
  }
}
