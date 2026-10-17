// The Reels screen's rebuild selectors (pure move out of
// `reels_screen.dart`, packet R15): the swipe list, progress bar and
// overlay inputs, and the widget that rebuilds only when its selected
// value changes.
part of 'reels_screen.dart';

/// Swipe list inputs; the list rebuilds only when one of them changes.
@immutable
class _PagerView {
  const _PagerView({
    required this.ids,
    required this.settled,
    required this.slotScene,
    required this.locked,
    required this.started,
    required this.loading,
    required this.failed,
    required this.fillScreen,
    required this.paused,
  });

  factory _PagerView.of(ReelsRuntime r) {
    final ReelsState s = r.state;
    final ReelsScreen? sc = s.screen;
    return _PagerView(
      ids: s.sceneIds,
      settled: sc?.settledPage ?? 0,
      slotScene: sc?.slotScene ?? const <String?>[null, null, null],
      locked: sc != null && (sc.fast || sc.barDragging),
      started: s.started,
      loading: s.isLoading,
      failed: r.loadFailure != null,
      fillScreen: s.fillScreen,
      paused: sc?.isPaused ?? false,
    );
  }

  final List<String> ids;
  final int settled;
  final List<String?> slotScene;

  /// Swiping is off while scrubbing (`ReelsPage.kt:488`) or held at 2x.
  final bool locked;
  final bool started;
  final bool loading;
  final bool failed;

  /// D90 2a: edge to edge (true) or fitted with even margins (false).
  final bool fillScreen;

  /// D163: the settled reel is paused (the video's semantics value).
  final bool paused;

  @override
  bool operator ==(Object other) =>
      other is _PagerView &&
      identical(other.ids, ids) &&
      other.settled == settled &&
      listEquals(other.slotScene, slotScene) &&
      other.locked == locked &&
      other.started == started &&
      other.loading == loading &&
      other.failed == failed &&
      other.fillScreen == fillScreen &&
      other.paused == paused;

  @override
  int get hashCode => Object.hash(
    identityHashCode(ids),
    settled,
    locked,
    started,
    loading,
    failed,
    fillScreen,
    paused,
  );
}

/// Progress bar inputs.
@immutable
class _ProgressInputs {
  const _ProgressInputs(this.values, this.markers);

  static _ProgressInputs? of(ReelsRuntime r) {
    final ReelsScreen? sc = r.state.screen;
    if (sc == null || r.state.isEmpty) return null;
    return _ProgressInputs(<Object?>[
      sc.positionMs,
      sc.durationMs,
      sc.isPaused,
      sc.barFocused,
      sc.barDragging,
      sc.scrubPositionMs,
      sc.settledPage,
    ], sc.markerPositionsMs);
  }

  final List<Object?> values;
  final List<int> markers;

  @override
  bool operator ==(Object other) =>
      other is _ProgressInputs &&
      listEquals(other.values, values) &&
      identical(other.markers, markers);

  @override
  int get hashCode =>
      Object.hash(Object.hashAll(values), identityHashCode(markers));
}

/// Overlay inputs.
@immutable
class _OverlayView {
  const _OverlayView(this.overlay, this.values, this.infoMissing);

  static _OverlayView of(ReelsRuntime r) {
    final ReelsState s = r.state;
    final ReelsOverlay o = s.screen?.overlay ?? ReelsOverlay.none;
    return _OverlayView(o, <Object?>[
      s.sort,
      s.filter.name,
      s.savedFilters,
      s.savedFiltersLoading,
      s.savedFiltersFailure,
      s.savedFiltersReads,
      s.pins,
      s.filter.savedFilterId,
      s.loop,
      s.autoAdvance,
      s.quickFilters,
      s.quickSettings,
      s.picks,
      s.sceneDetailId,
    ], o == ReelsOverlay.info && s.sceneDetailId == null && r.infoMissing);
  }

  final ReelsOverlay overlay;
  final List<Object?> values;
  final bool infoMissing;

  @override
  bool operator ==(Object other) =>
      other is _OverlayView &&
      other.overlay == overlay &&
      other.infoMissing == infoMissing &&
      listEquals(other.values, values);

  @override
  int get hashCode => Object.hash(overlay, infoMissing, Object.hashAll(values));
}

/// Rebuilds [builder] only when [select] of the runtime changes.
class _ReelsSelect<T> extends StatefulWidget {
  const _ReelsSelect({
    super.key,
    required this.runtime,
    required this.select,
    required this.builder,
  });

  final ReelsRuntime runtime;
  final T Function(ReelsRuntime runtime) select;
  final Widget Function(BuildContext context, T value) builder;

  @override
  State<_ReelsSelect<T>> createState() => _ReelsSelectState<T>();
}

class _ReelsSelectState<T> extends State<_ReelsSelect<T>> {
  late T _value;

  @override
  void initState() {
    super.initState();
    _value = widget.select(widget.runtime);
    widget.runtime.addListener(_changed);
  }

  @override
  void didUpdateWidget(_ReelsSelect<T> old) {
    super.didUpdateWidget(old);
    if (!identical(old.runtime, widget.runtime)) {
      old.runtime.removeListener(_changed);
      widget.runtime.addListener(_changed);
    }
    _value = widget.select(widget.runtime);
  }

  @override
  void dispose() {
    widget.runtime.removeListener(_changed);
    super.dispose();
  }

  void _changed() {
    final T next = widget.select(widget.runtime);
    if (next != _value) setState(() => _value = next);
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _value);
}
