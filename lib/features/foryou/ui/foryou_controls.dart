/// Building blocks of the For you settings page (D77, design B): section
/// headings, the style radio cards, the five-stop sliders with their Auto
/// badge, switch rows and the paused note. Sliders apply when let go, so
/// a drag does not re-rank on every step.
library;

import 'package:flutter/material.dart';

import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';

/// A section heading with an icon and an optional line under it.
class ForYouHeading extends StatelessWidget {
  const ForYouHeading({
    super.key,
    required this.icon,
    required this.title,
    this.sub,
  });

  final IconData icon;
  final String title;
  final String? sub;

  @override
  Widget build(BuildContext context) {
    final TextTheme t = Theme.of(context).textTheme;
    final StashPalette p = StashPalette.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        StashTokens.space4,
        StashTokens.space4,
        StashTokens.space4,
        StashTokens.space2,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Semantics(
            header: true,
            child: Row(
              children: <Widget>[
                Icon(icon, size: StashTokens.iconSm, color: p.textMuted),
                const SizedBox(width: StashTokens.space2),
                Expanded(
                  child: Text(
                    title,
                    style: t.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
          if (sub != null)
            Padding(
              padding: const EdgeInsets.only(top: StashTokens.space1),
              child: Text(
                sub!,
                style: t.bodySmall?.copyWith(color: p.textMuted),
              ),
            ),
        ],
      ),
    );
  }
}

/// A thin divider between sections.
class ForYouDivider extends StatelessWidget {
  const ForYouDivider({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: StashTokens.space2),
    child: Divider(
      height: 1,
      thickness: 1,
      color: StashPalette.of(context).outlineVariant,
    ),
  );
}

/// One style as a radio card: name, an optional tag ("Edited") and one
/// line; [onMore] adds its ⋮ (D83.6).
class ForYouStyleCard extends StatelessWidget {
  const ForYouStyleCard({
    super.key,
    required this.name,
    required this.line,
    required this.selected,
    required this.onTap,
    this.dim = false,
    this.tag,
    this.onMore,
    this.moreKey,
    this.moreLabel,
  });

  final String name;
  final String line;
  final bool selected;
  final bool dim;
  final VoidCallback onTap;

  /// A small accent pill after the name ("Edited").
  final String? tag;

  /// The ⋮ button: opens the style's menu anchored to [BuildContext].
  final ValueChanged<BuildContext>? onMore;
  final Key? moreKey;
  final String? moreLabel;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    final Color accent = Theme.of(context).colorScheme.primary;
    final Widget content = Opacity(
      opacity: dim ? 0.6 : 1,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _Radio(selected: selected),
          const SizedBox(width: StashTokens.space3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Flexible(
                      child: Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (tag != null) ...<Widget>[
                      const SizedBox(width: StashTokens.space2),
                      ForYouTag(text: tag!),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  line,
                  maxLines: onMore == null ? null : 1,
                  overflow: onMore == null ? null : TextOverflow.ellipsis,
                  style: t.bodySmall?.copyWith(color: p.textMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: StashTokens.space4,
        vertical: StashTokens.space1,
      ),
      child: AnimatedContainer(
        duration: StashMotion.of(context, StashTokens.durFade),
        decoration: BoxDecoration(
          color: selected ? accent.withValues(alpha: 0.10) : p.card,
          borderRadius: BorderRadius.circular(StashTokens.radiusMd),
          border: Border.all(
            color: selected ? accent : p.outlineVariant,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: <Widget>[
            Expanded(
              child: StashPressable(
                onTap: onTap,
                semanticLabel: tag == null
                    ? '$name. $line'
                    : '$name, $tag. $line',
                selected: selected,
                isButton: true,
                excludeSemantics: true,
                pressScale: StashTokens.pressScaleRow,
                borderRadius: BorderRadius.circular(StashTokens.radiusMd),
                child: Container(
                  constraints: const BoxConstraints(
                    minHeight: StashTokens.minTouchTarget,
                  ),
                  padding: EdgeInsets.fromLTRB(
                    StashTokens.space3,
                    StashTokens.space3,
                    onMore == null ? StashTokens.space3 : 0,
                    StashTokens.space3,
                  ),
                  child: content,
                ),
              ),
            ),
            if (onMore != null)
              Builder(
                builder: (BuildContext anchor) => StashIconButton(
                  key: moreKey,
                  icon: Icons.more_vert_rounded,
                  semanticLabel: moreLabel ?? name,
                  variant: StashIconButtonVariant.muted,
                  onPressed: () => onMore!(anchor),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// A small accent pill ("Edited").
class ForYouTag extends StatelessWidget {
  const ForYouTag({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final Color accent = Theme.of(context).colorScheme.primary;
    final Color ink = StashPalette.of(context).accentText;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: ink == accent ? 0.14 : 0.10),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: ink, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _Radio extends StatelessWidget {
  const _Radio({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    final Color accent = Theme.of(context).colorScheme.primary;
    final StashPalette p = StashPalette.of(context);
    return Container(
      width: 20,
      height: 20,
      margin: const EdgeInsets.only(top: 1),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: selected ? accent : p.textMuted, width: 2),
      ),
      alignment: Alignment.center,
      child: selected
          ? Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
            )
          : null,
    );
  }
}

/// A five-stop slider (Off … Most, or Paused … Very fast). [auto] draws
/// the hollow knob and a filled "Auto" badge; otherwise the badge reads
/// "↺ Auto" and puts the slider back on Auto. [hint] sits under it.
class ForYouStopSlider extends StatefulWidget {
  const ForYouStopSlider({
    super.key,
    required this.id,
    required this.label,
    required this.value,
    required this.words,
    required this.onChanged,
    this.auto,
    this.onAuto,
    this.hint,
    this.start,
    this.end,
    this.warn = false,
  });

  final String id;
  final String label;

  /// The stop shown (Auto's when on Auto).
  final int value;

  /// Word of each stop.
  final String Function(int stop) words;
  final ValueChanged<int> onChanged;

  /// On Auto (null: the slider has no Auto, e.g. learning speed).
  final bool? auto;

  /// The badge's tap (to Auto, or explain Auto).
  final VoidCallback? onAuto;
  final String? hint;
  final String? start;
  final String? end;

  /// Drawn in the warning colour (learning paused).
  final bool warn;

  @override
  State<ForYouStopSlider> createState() => _ForYouStopSliderState();
}

class _ForYouStopSliderState extends State<ForYouStopSlider> {
  int? _drag;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    final StashPalette p = StashPalette.of(context);
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final int shown = _drag ?? widget.value;
    final bool auto = _drag == null && (widget.auto ?? false);
    final Color active = widget.warn
        ? p.queued
        : auto
        ? p.textMuted
        : scheme.primary;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        StashTokens.space4,
        StashTokens.space2,
        StashTokens.space4,
        StashTokens.space1,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(child: Text(widget.label, style: t.bodyMedium)),
              if (widget.auto != null)
                _AutoBadge(
                  key: ValueKey<String>('foryou-auto-${widget.id}'),
                  auto: auto,
                  label: auto ? l.forYouAuto : l.forYouAuto,
                  semanticLabel: auto ? l.forYouAuto : l.forYouBackToAuto,
                  onTap: widget.onAuto,
                ),
              const SizedBox(width: StashTokens.space2),
              Text(
                widget.words(shown),
                key: ValueKey<String>('foryou-value-${widget.id}'),
                style: t.labelLarge?.copyWith(
                  color: widget.warn
                      ? p.queued
                      : auto
                      ? p.textMuted
                      : p.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: active,
              thumbColor: active,
              activeTickMarkColor: p.wall.withValues(alpha: 0.6),
              thumbShape: auto
                  ? _HollowThumb(ring: p.textMuted, fill: p.wall)
                  : const RoundSliderThumbShape(enabledThumbRadius: 9),
              showValueIndicator: ShowValueIndicator.never,
            ),
            child: Slider(
              key: ValueKey<String>('foryou-slider-${widget.id}'),
              value: shown.toDouble(),
              max: 4,
              divisions: 4,
              semanticFormatterCallback: (double v) =>
                  '${widget.label} ${widget.words(v.round())}',
              onChanged: (double v) => setState(() => _drag = v.round()),
              onChangeEnd: (double v) {
                setState(() => _drag = null);
                widget.onChanged(v.round());
              },
            ),
          ),
          if (widget.start != null && widget.end != null)
            _Ends(start: widget.start!, end: widget.end!),
          if (widget.hint != null)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                widget.hint!,
                key: ValueKey<String>('foryou-hint-${widget.id}'),
                style: t.bodySmall?.copyWith(color: p.textMuted),
              ),
            ),
        ],
      ),
    );
  }
}

class _Ends extends StatelessWidget {
  const _Ends({required this.start, required this.end});

  final String start;
  final String end;

  @override
  Widget build(BuildContext context) {
    final TextStyle? s = Theme.of(context).textTheme.labelSmall
        ?.copyWith(color: StashPalette.of(context).textMuted);
    return Row(
      children: <Widget>[
        Expanded(child: Text(start, style: s)),
        Expanded(
          child: Text(end, textAlign: TextAlign.end, style: s),
        ),
      ],
    );
  }
}

class _AutoBadge extends StatelessWidget {
  const _AutoBadge({
    super.key,
    required this.auto,
    required this.label,
    required this.semanticLabel,
    required this.onTap,
  });

  final bool auto;
  final String label;
  final String semanticLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final Color accent = Theme.of(context).colorScheme.primary;
    return Semantics(
      button: true,
      label: semanticLabel,
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(StashTokens.radiusSm),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 32),
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: auto
                    ? accent.withValues(
                        alpha: p.accentText == accent ? 0.16 : 0.10,
                      )
                    : null,
                border: auto ? null : Border.all(color: p.outline),
                borderRadius: BorderRadius.circular(StashTokens.radiusSm),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (!auto) ...<Widget>[
                    Icon(Icons.undo_rounded, size: 14, color: p.textMuted),
                    const SizedBox(width: 2),
                  ],
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: auto ? p.accentText : p.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The knob of a slider on Auto: a hollow grey ring.
class _HollowThumb extends SliderComponentShape {
  const _HollowThumb({required this.ring, required this.fill});

  final Color ring;
  final Color fill;

  static const double _r = 9;

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) =>
      const Size.fromRadius(_r);

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    final Canvas c = context.canvas;
    c.drawCircle(center, _r, Paint()..color = fill);
    c.drawCircle(
      center,
      _r - 1,
      Paint()
        ..color = ring
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }
}

/// A smooth 0–100 slider (Discover, the Home mix) applied when let go.
class ForYouSmoothSlider extends StatefulWidget {
  const ForYouSmoothSlider({
    super.key,
    required this.sliderKey,
    required this.label,
    required this.value,
    required this.step,
    required this.onChanged,
    required this.start,
    required this.end,
    this.valueText,
    this.hint,
  });

  final Key sliderKey;
  final String label;
  final double value;
  final double step;
  final ValueChanged<double> onChanged;
  final String start;
  final String end;

  /// The value as words (the mix); null shows none.
  final String Function(double v)? valueText;

  /// A muted line under the ends (the style editor's "Changed · …").
  final String? hint;

  @override
  State<ForYouSmoothSlider> createState() => _ForYouSmoothSliderState();
}

class _ForYouSmoothSliderState extends State<ForYouSmoothSlider> {
  double? _drag;

  double _snap(double v) => (v / widget.step).roundToDouble() * widget.step;

  @override
  Widget build(BuildContext context) {
    final TextTheme t = Theme.of(context).textTheme;
    final double shown = _drag ?? widget.value;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        StashTokens.space4,
        StashTokens.space2,
        StashTokens.space4,
        StashTokens.space1,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(child: Text(widget.label, style: t.bodyMedium)),
              if (widget.valueText != null)
                Text(
                  widget.valueText!(shown),
                  style: t.labelLarge?.copyWith(fontWeight: FontWeight.w600),
                ),
            ],
          ),
          Slider(
            key: widget.sliderKey,
            value: shown.clamp(0, 100),
            max: 100,
            divisions: (100 / widget.step).round(),
            semanticFormatterCallback: (double v) =>
                '${widget.label} ${widget.valueText?.call(v) ?? v.round()}',
            onChanged: (double v) => setState(() => _drag = _snap(v)),
            onChangeEnd: (double v) {
              setState(() => _drag = null);
              widget.onChanged(_snap(v));
            },
          ),
          _Ends(start: widget.start, end: widget.end),
          if (widget.hint != null)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                widget.hint!,
                style: t.bodySmall?.copyWith(
                  color: StashPalette.of(context).textMuted,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A switch row; [locked] greys the switch (the last kind left on).
class ForYouSwitchRow extends StatelessWidget {
  const ForYouSwitchRow({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.sub,
    this.locked = false,
  });

  final String title;
  final String? sub;
  final bool value;
  final bool locked;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => SwitchListTile(
    title: Text(title),
    subtitle: sub == null ? null : Text(sub!),
    value: value,
    onChanged: onChanged,
    thumbIcon: locked
        ? const WidgetStatePropertyAll<Icon>(Icon(Icons.lock_rounded, size: 14))
        : null,
  );
}

/// The amber note under the learning slider while paused.
class ForYouPausedNote extends StatelessWidget {
  const ForYouPausedNote({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        StashTokens.space4,
        StashTokens.space1,
        StashTokens.space4,
        StashTokens.space2,
      ),
      child: Container(
        key: const ValueKey<String>('foryou-paused-note'),
        padding: const EdgeInsets.all(StashTokens.space2 + 2),
        decoration: BoxDecoration(
          color: p.queued.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(StashTokens.radiusMd),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(Icons.pause_circle_outline_rounded, size: 16, color: p.queued),
            const SizedBox(width: StashTokens.space2),
            Expanded(
              child: Text(
                text,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: p.textPrimary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
