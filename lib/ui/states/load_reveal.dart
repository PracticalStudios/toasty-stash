import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../../app/launch/launch_reveal.dart';
import '../../app/theme/tokens.dart';
import '../foundation/motion.dart';

/// Where a [LoadReveal] is in its load.
enum LoadRevealPhase {
  /// No content yet: the placeholder shows.
  waiting,

  /// The content is in but hidden under the placeholder while its
  /// visible pictures load (at most [StashTokens.durRevealCap]).
  holding,

  /// The content shows (fading in over the placeholder, then alone).
  shown,
}

/// A picture inside a [LoadReveal]'s content that the reveal may wait
/// for (D172 Q2 B). [MediaImage] is one; [RevealHold.register] returns
/// it.
abstract class RevealMember {
  /// The picture has painted its first frame.
  void ready();

  /// The picture went away (or changed to one it no longer waits on).
  void leave();
}

/// The reveal a picture belongs to while it is holding (D172 Q2 B).
abstract class RevealHold {
  /// The nearest reveal above [context] that is still holding its
  /// content, or null (no reveal, or it already showed). No dependency:
  /// a picture asks once, when it starts loading.
  static RevealHold? holdingOf(BuildContext context) {
    final InheritedElement? e = context
        .getElementForInheritedWidgetOfExactType<_RevealScope>();
    final RevealHold? hold = (e?.widget as _RevealScope?)?.hold;
    return hold != null && hold.holding ? hold : null;
  }

  /// The content is still hidden: a picture that paints now needs no
  /// fade of its own (the whole row fades in together).
  bool get holding;

  /// A picture at [context] starts loading; the reveal waits for it only
  /// if it sits in the visible part of the reveal's box.
  RevealMember register(BuildContext context);
}

/// The one "appear together" rule of the app (D172 Q2 B, Q3 C, Q5 C).
///
/// While [child] is null the [placeholder] shows (the screen's skeleton,
/// shaped like the real layout). When [child] arrives, it is built at
/// once but kept hidden under the placeholder until every picture in the
/// visible part of this box has painted, or [StashTokens.durRevealCap]
/// (0.5 s) has passed, whichever comes first; then the whole visible row
/// fades in as a unit over [StashTokens.durImageFade] (260 ms; see
/// [LoadReveal.fadeDuration]) while the
/// placeholder fades out. Pictures that miss the cap fade in alone, as
/// they always did; pictures below the fold never hold the reveal, so
/// further down text comes first (Q5 C).
///
/// * A reveal built with its content already there (a cached screen)
///   shows it at once: nothing waits, nothing fades.
/// * [child] going back to null (a reload into the loading look) shows
///   the placeholder again; the next arrival holds again.
/// * Reduced motion: the same hold, then a cut (no fades).
/// * No failure look (D150): a picture that never comes keeps its own
///   loading look after the cap.
///
/// While holding, the content takes no touches and is hidden from
/// screen readers (the placeholder's region announces loading). The
/// content keeps its element across every phase, so its state (scroll
/// controllers, focus) survives the reveal.
///
/// Cost: the content and the placeholder are both built for at most
/// 0.5 s; a ticker runs only while holding or fading (≤ 0.8 s). After the
/// fade the wrapper paints the content directly (no layer).
///
/// Once [child] exists it alone sets the size (the placeholder is clipped
/// over it), so nothing below moves after the reveal frame.
///
/// [LoadReveal.sliver] does the same inside a scroll view: [placeholder]
/// and [child] are slivers laid over each other in one slot (the content
/// sets the slot's size as soon as it is there; the placeholder covers
/// what shows of it), so the slivers around it (headers, chip rows,
/// footers) keep their elements and scroll position.
class LoadReveal extends StatefulWidget {
  const LoadReveal({
    super.key,
    required this.placeholder,
    this.child,
    this.animate = true,
    this.totalCap,
    this.fadeDuration = StashTokens.durImageFade,
    this.onShown,
  }) : sliver = false;

  /// The sliver form: [placeholder] and [child] are slivers.
  const LoadReveal.sliver({
    super.key,
    required this.placeholder,
    this.child,
    this.animate = true,
    this.totalCap,
    this.fadeDuration = StashTokens.durImageFade,
    this.onShown,
  }) : sliver = true;

  /// False: the reveal is a cut (no fade), e.g. a kind switch in Search
  /// (D91.5). The hold still applies.
  final bool animate;

  /// How long the content fades in over the placeholder: D172 Q3 C's
  /// 260 ms ([StashTokens.durImageFade]) unless a screen's own decision
  /// set another (Search keeps D92's 200 ms). Zero under reduced motion.
  final Duration fadeDuration;

  /// When the screen already waits by its own rule before it hands over
  /// [child] (Search's D92 reveal: at most 1.2 s), the picture hold must
  /// not stack on that wait: the wait so far (the placeholder's time on
  /// screen) plus the hold is capped at this. The hold is then
  /// min([StashTokens.durRevealCap], [totalCap] - waited), never negative.
  /// Null: the hold is always up to [StashTokens.durRevealCap].
  final Duration? totalCap;

  /// Called once the content shows alone: its fade has finished, or it
  /// was there from the first build. Again after each later arrival.
  final VoidCallback? onShown;

  /// The loading look, shaped like [child] so nothing jumps.
  final Widget placeholder;

  /// The content; null while it is loading.
  final Widget? child;

  /// [placeholder] and [child] are slivers.
  final bool sliver;

  @override
  State<LoadReveal> createState() => LoadRevealState();
}

/// State of a [LoadReveal]; public for tests.
class LoadRevealState extends State<LoadReveal>
    with TickerProviderStateMixin
    implements RevealHold {
  static const Key _contentKey = ValueKey<String>('load-reveal-content');
  static const Key _placeholderKey = ValueKey<String>(
    'load-reveal-placeholder',
  );

  late final AnimationController _fade = AnimationController(
    vsync: this,
    duration: StashTokens.durImageFade,
  );
  late final Animation<double> _contentOpacity = CurvedAnimation(
    parent: _fade,
    curve: StashTokens.easeSheet,
  );
  late final Animation<double> _placeholderOpacity = ReverseAnimation(
    _contentOpacity,
  );
  late final Ticker _clock = createTicker((_) => _tick());

  LoadRevealPhase _phase = LoadRevealPhase.waiting;
  Duration? _holdStart;

  /// Whether this arrival began while a cold start's splash was still held.
  /// Decided in [_hold], so a release in the middle of the picture hold
  /// (the launch cap) still ends in a cut.
  bool _beganBehindSplash = false;

  /// Frame time the placeholder started to wait (null: not in a frame).
  Duration? _waitStart;

  /// How long the picture hold may last this time.
  Duration _holdCap = StashTokens.durRevealCap;
  final Set<_Member> _members = <_Member>{};

  /// Where the load is (tests).
  @visibleForTesting
  LoadRevealPhase get phase => _phase;

  /// The content's fade, 0..1 (tests).
  @visibleForTesting
  double get fade => _fade.value;

  @override
  bool get holding => _phase == LoadRevealPhase.holding;

  @override
  void initState() {
    super.initState();
    if (widget.child != null) {
      _phase = LoadRevealPhase.shown;
      _fade.value = 1;
      _shownAfterFrame();
    } else {
      _waitStart = _frameStamp();
    }
    _fade.addStatusListener(_faded);
  }

  @override
  void didUpdateWidget(LoadReveal oldWidget) {
    super.didUpdateWidget(oldWidget);
    final bool had = oldWidget.child != null;
    final bool has = widget.child != null;
    if (!had && has) {
      _hold();
    } else if (had && !has) {
      _clock.stop();
      _members.clear();
      _fade.value = 0;
      _phase = LoadRevealPhase.waiting;
      _waitStart = _frameStamp();
    }
  }

  static Duration? _frameStamp() =>
      SchedulerBinding.instance.schedulerPhase == SchedulerPhase.idle
      ? null
      : SchedulerBinding.instance.currentFrameTimeStamp;

  void _hold() {
    _phase = LoadRevealPhase.holding;
    _beganBehindSplash = LaunchReveal.holding;
    _members.clear();
    // The cap counts from the frame the content arrived in.
    _holdStart = _frameStamp();
    _holdCap = StashTokens.durRevealCap;
    final Duration? total = widget.totalCap;
    final Duration? waitStart = _waitStart;
    if (total != null && waitStart != null && _holdStart != null) {
      // The wait so far counts against the screen's own cap.
      final Duration left = total - (_holdStart! - waitStart);
      if (left < _holdCap) {
        _holdCap = left < Duration.zero ? Duration.zero : left;
      }
    }
    _fade.value = 0;
    if (_clock.isActive) _clock.stop();
    _clock.start();
  }

  void _tick() {
    if (_phase != LoadRevealPhase.holding) {
      _clock.stop();
      return;
    }
    final Duration now = SchedulerBinding.instance.currentFrameTimeStamp;
    final Duration start = _holdStart ??= now;
    if (now - start >= _holdCap || !_waitingOnVisible()) {
      _reveal();
    }
  }

  /// Whether a picture in the visible part of this box (the sliver form:
  /// of its scroll view) is still loading.
  bool _waitingOnVisible() {
    final RenderObject? self = widget.sliver
        ? Scrollable.maybeOf(context)?.context.findRenderObject()
        : context.findRenderObject();
    if (self is! RenderBox || !self.attached || !self.hasSize) return true;
    final Rect area = self.localToGlobal(Offset.zero) & self.size;
    for (final _Member m in _members) {
      if (m.done) continue;
      final RenderObject? r = m.context.mounted
          ? m.context.findRenderObject()
          : null;
      // A box or a sliver (a list's placeholder waiting for its data).
      if (r == null || !r.attached) continue;
      if (r is RenderBox && !r.hasSize) continue;
      if (r is RenderSliver && r.geometry == null) continue;
      final Rect at = MatrixUtils.transformRect(
        r.getTransformTo(null),
        r.paintBounds,
      );
      if (!at.isEmpty && at.overlaps(area)) return true;
    }
    return false;
  }

  void _reveal() {
    _clock.stop();
    _members.clear();
    setState(() => _phase = LoadRevealPhase.shown);
    if (!widget.animate ||
        StashMotion.reduced(context) ||
        // An arrival that began behind a cold start's splash is a cut, even
        // if the splash leaves mid-hold: nothing fades in after the reveal.
        _beganBehindSplash) {
      // Completes the fade at once: [_faded] reports the content shown.
      _fade.value = 1;
    } else {
      _fade.duration = widget.fadeDuration;
      _fade.forward(from: 0);
    }
  }

  void _faded(AnimationStatus status) {
    // The placeholder leaves the tree once the content fully shows.
    if (status == AnimationStatus.completed && mounted) {
      setState(() {});
      _shownAfterFrame();
    }
  }

  /// [LoadReveal.onShown] once the frame with the content alone is built.
  void _shownAfterFrame() {
    if (widget.onShown == null) return;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (mounted && _phase == LoadRevealPhase.shown) widget.onShown?.call();
    });
  }

  @override
  RevealMember register(BuildContext context) {
    final _Member m = _Member(this, context);
    if (holding) _members.add(m);
    return m;
  }

  @override
  void dispose() {
    _clock.dispose();
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Widget? child = widget.child;
    final bool hidden = _phase != LoadRevealPhase.shown;
    final bool placeholderUp = child == null || !_fade.isCompleted;
    if (widget.sliver) {
      return _SliverOverlay(
        hasContent: child != null,
        children: <Widget>[
          if (child != null)
            KeyedSubtree(
              key: _contentKey,
              child: _RevealScope(
                hold: this,
                child: SliverIgnorePointer(
                  ignoring: hidden,
                  // At opacity 0 the content is also out of semantics.
                  sliver: SliverFadeTransition(
                    opacity: _contentOpacity,
                    sliver: child,
                  ),
                ),
              ),
            ),
          if (placeholderUp)
            KeyedSubtree(
              key: _placeholderKey,
              child: SliverIgnorePointer(
                ignoring: !hidden,
                sliver: SliverFadeTransition(
                  opacity: _placeholderOpacity,
                  sliver: widget.placeholder,
                ),
              ),
            ),
        ],
      );
    }
    return Stack(
      fit: StackFit.passthrough,
      children: <Widget>[
        if (child != null)
          KeyedSubtree(
            key: _contentKey,
            child: _RevealScope(
              hold: this,
              child: IgnorePointer(
                ignoring: hidden,
                child: ExcludeSemantics(
                  excluding: hidden,
                  child: FadeTransition(opacity: _contentOpacity, child: child),
                ),
              ),
            ),
          ),
        if (placeholderUp)
          // With no content the placeholder alone sets the size. Once the
          // content exists it alone sets the size and the placeholder is
          // laid over it, top-aligned and clipped by the Stack (as the
          // sliver form does), so a size mismatch resolves when the data
          // lands, never after the fade. A Positioned with no edges is a
          // plain child, so the placeholder keeps its element (and its
          // shimmer) across that switch.
          Positioned(
            left: child == null ? null : 0,
            right: child == null ? null : 0,
            top: child == null ? null : 0,
            child: _StackBounded(
              child: KeyedSubtree(
                key: _placeholderKey,
                child: IgnorePointer(
                  ignoring: !hidden,
                  child: ExcludeSemantics(
                    excluding: !hidden,
                    child: FadeTransition(
                      opacity: _placeholderOpacity,
                      child: widget.placeholder,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Lays a positioned placeholder out under the same height limit the
/// Stack itself got (a Stack gives a positioned child with only a top edge
/// no height limit at all, which would break a scrollable placeholder in a
/// bounded slot). The width stays as the Positioned set it.
class _StackBounded extends SingleChildRenderObjectWidget {
  const _StackBounded({required Widget super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderStackBounded();
}

class _RenderStackBounded extends RenderProxyBox {
  // The Stack's own height limit is read from the parent, not from this
  // box's constraints, so a change of only that limit (same width) may skip
  // this layout for the <= 0.8 s the placeholder is still up; the
  // placeholder is clipped by the Stack meanwhile, so nothing overflows.
  @override
  void performLayout() {
    final RenderObject? up = parent;
    final double max = up is RenderBox && up.hasSize
        ? up.constraints.maxHeight
        : constraints.maxHeight;
    final RenderBox? c = child;
    if (c == null) {
      size = constraints.smallest;
      return;
    }
    // Not positioned (no content yet): the Stack's own constraints, so a
    // tight slot stays tight. Positioned: no minimum (0).
    final double min = constraints.minHeight > max
        ? max
        : constraints.minHeight;
    c.layout(
      BoxConstraints(
        minWidth: constraints.minWidth,
        maxWidth: constraints.maxWidth,
        minHeight: min,
        maxHeight: max,
      ),
      parentUsesSize: true,
    );
    size = constraints.constrain(c.size);
  }
}

class _Member implements RevealMember {
  _Member(this.owner, this.context);

  final LoadRevealState owner;
  final BuildContext context;
  bool done = false;

  @override
  void ready() => done = true;

  @override
  void leave() {
    done = true;
    owner._members.remove(this);
  }
}

class _RevealScope extends InheritedWidget {
  const _RevealScope({required this.hold, required super.child});

  final RevealHold hold;

  @override
  bool updateShouldNotify(_RevealScope oldWidget) => false;
}

/// The slot of [LoadReveal.sliver]: the content sliver (when there is
/// one) with the placeholder sliver laid over it.
///
/// * The content sets the slot's size and scroll extents from the moment
///   it is there (also while hidden), so a scroll position restored or
///   kept by the list is measured against the real list, never the
///   skeleton.
/// * The placeholder covers the visible part of the slot: laid out as if
///   the slot started at the top of what shows, painted there, and
///   clipped to the content's painted area (a short list shows a short
///   skeleton; nothing spills over the footer).
/// * With no content the placeholder alone sets the slot.
class _SliverOverlay extends MultiChildRenderObjectWidget {
  const _SliverOverlay({required this.hasContent, required super.children});

  /// The first child is the content.
  final bool hasContent;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderSliverOverlay(hasContent);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderSliverOverlay renderObject,
  ) {
    renderObject.hasContent = hasContent;
  }
}

class _OverlayParentData extends ParentData
    with ContainerParentDataMixin<RenderSliver> {}

class _RenderSliverOverlay extends RenderSliver
    with ContainerRenderObjectMixin<RenderSliver, _OverlayParentData> {
  _RenderSliverOverlay(this._hasContent);

  bool _hasContent;
  bool get hasContent => _hasContent;
  set hasContent(bool value) {
    if (value == _hasContent) return;
    _hasContent = value;
    markNeedsLayout();
  }

  RenderSliver? get _content => _hasContent ? firstChild : null;

  /// The placeholder: the last child, unless that is the content.
  RenderSliver? get _placeholder {
    final RenderSliver? last = lastChild;
    return last == null || last == _content ? null : last;
  }

  final LayerHandle<ClipRectLayer> _clip = LayerHandle<ClipRectLayer>();

  @override
  void setupParentData(RenderObject child) {
    if (child.parentData is! _OverlayParentData) {
      child.parentData = _OverlayParentData();
    }
  }

  @override
  void performLayout() {
    final RenderSliver? content = _content;
    final RenderSliver? placeholder = _placeholder;
    if (content != null) {
      content.layout(constraints, parentUsesSize: true);
      final SliverGeometry g = content.geometry!;
      if (g.scrollOffsetCorrection != null) {
        geometry = SliverGeometry(
          scrollOffsetCorrection: g.scrollOffsetCorrection,
        );
        return;
      }
      geometry = g;
      // The skeleton fills what shows of the slot, from its top.
      placeholder?.layout(
        constraints.copyWith(scrollOffset: 0, cacheOrigin: 0),
        parentUsesSize: true,
      );
      return;
    }
    if (placeholder == null) {
      geometry = SliverGeometry.zero;
      return;
    }
    placeholder.layout(constraints, parentUsesSize: true);
    geometry = placeholder.geometry;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final RenderSliver? content = _content;
    final RenderSliver? placeholder = _placeholder;
    if (content != null && content.geometry!.visible) {
      context.paintChild(content, offset);
    }
    if (placeholder == null || !placeholder.geometry!.visible) {
      _clip.layer = null;
      return;
    }
    if (content == null) {
      _clip.layer = null;
      context.paintChild(placeholder, offset);
      return;
    }
    final double extent = geometry!.paintExtent;
    if (extent <= 0) {
      _clip.layer = null;
      return;
    }
    final Rect area = switch (constraints.axis) {
      Axis.vertical => Rect.fromLTWH(
        offset.dx,
        offset.dy,
        constraints.crossAxisExtent,
        extent,
      ),
      Axis.horizontal => Rect.fromLTWH(
        offset.dx,
        offset.dy,
        extent,
        constraints.crossAxisExtent,
      ),
    };
    _clip.layer = context.pushClipRect(
      needsCompositing,
      Offset.zero,
      area,
      (PaintingContext c, Offset o) => c.paintChild(placeholder, offset),
      oldLayer: _clip.layer,
    );
  }

  @override
  void dispose() {
    _clip.layer = null;
    super.dispose();
  }

  @override
  bool hitTestChildren(
    SliverHitTestResult result, {
    required double mainAxisPosition,
    required double crossAxisPosition,
  }) {
    RenderSliver? child = lastChild;
    while (child != null) {
      if (child.geometry!.hitTestExtent > 0 &&
          child.hitTest(
            result,
            mainAxisPosition: mainAxisPosition,
            crossAxisPosition: crossAxisPosition,
          )) {
        return true;
      }
      child = childBefore(child);
    }
    return false;
  }

  @override
  double childMainAxisPosition(RenderObject child) => 0;

  @override
  double childCrossAxisPosition(RenderObject child) => 0;

  @override
  double? childScrollOffset(RenderObject child) => 0;

  @override
  void applyPaintTransform(RenderObject child, Matrix4 transform) {
    // Every child paints where the slot does.
  }
}

/// Holds a [LoadReveal]'s row for something that is not a picture yet
/// (D172 Q2 B): while [waiting] (a card's cover address still loading),
/// the reveal around it counts it like a loading picture, within the same
/// 0.5 s cap. Outside a holding reveal it only draws [child].
class RevealWait extends StatefulWidget {
  const RevealWait({super.key, required this.waiting, required this.child});

  final bool waiting;
  final Widget child;

  @override
  State<RevealWait> createState() => _RevealWaitState();
}

class _RevealWaitState extends State<RevealWait> {
  RevealMember? _member;
  bool _asked = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_asked) return;
    _asked = true;
    if (!widget.waiting) return;
    _member = RevealHold.holdingOf(context)?.register(context);
  }

  @override
  void didUpdateWidget(RevealWait oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.waiting) {
      _member?.ready();
      _member = null;
    }
  }

  @override
  void dispose() {
    _member?.leave();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
