/// Fine playback speed (YouTube "Custom" speed): a slider and - / +
/// buttons in 0.05 steps from 0.25x to 2x, applied as it changes. It sits
/// above the preset rows of the speed sheet.
library;

import 'package:flutter/material.dart';

import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import 'player_tokens.dart';

/// [v] rounded to the speed step and clamped to the speed range.
double snapSpeed(double v) {
  final double stepped =
      (v / PlayerTokens.speedStep).round() * PlayerTokens.speedStep;
  final double rounded = (stepped * 100).round() / 100;
  return rounded.clamp(PlayerTokens.speedMin, PlayerTokens.speedMax).toDouble();
}

/// "1.0", "1.25", "1.35".
String speedText(double v) =>
    v == v.roundToDouble() ? v.toStringAsFixed(1) : '${snapSpeed(v)}';

class SpeedStepper extends StatefulWidget {
  const SpeedStepper({
    super.key,
    required this.initial,
    required this.onChanged,
  });

  final double initial;
  final ValueChanged<double> onChanged;

  @override
  State<SpeedStepper> createState() => _SpeedStepperState();
}

class _SpeedStepperState extends State<SpeedStepper> {
  late double _v = snapSpeed(widget.initial);

  void _set(double v) {
    final double next = snapSpeed(v);
    if (next == _v) return;
    setState(() => _v = next);
    widget.onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    final int divisions =
        ((PlayerTokens.speedMax - PlayerTokens.speedMin) /
                PlayerTokens.speedStep)
            .round();
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        StashTokens.space4,
        StashTokens.space1,
        StashTokens.space4,
        StashTokens.space2,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Semantics(
            header: true,
            child: Text(
              l.playerSpeedCustom,
              style: t.labelMedium?.copyWith(color: p.textMuted),
            ),
          ),
          Row(
            children: <Widget>[
              StashIconButton(
                key: const ValueKey<String>('player-speed-down'),
                icon: Icons.remove_rounded,
                semanticLabel: l.playerSpeedSlower,
                onPressed: _v <= PlayerTokens.speedMin
                    ? null
                    : () => _set(_v - PlayerTokens.speedStep),
              ),
              Expanded(
                child: Text(
                  l.playerSpeedOption(speedText(_v)),
                  key: const ValueKey<String>('player-speed-value'),
                  textAlign: TextAlign.center,
                  style: t.titleMedium?.copyWith(
                    color: p.textPrimary,
                    fontFeatures: const <FontFeature>[
                      FontFeature.tabularFigures(),
                    ],
                  ),
                ),
              ),
              StashIconButton(
                key: const ValueKey<String>('player-speed-up'),
                icon: Icons.add_rounded,
                semanticLabel: l.playerSpeedFaster,
                onPressed: _v >= PlayerTokens.speedMax
                    ? null
                    : () => _set(_v + PlayerTokens.speedStep),
              ),
            ],
          ),
          Slider(
            key: const ValueKey<String>('player-speed-slider'),
            value: _v,
            min: PlayerTokens.speedMin,
            max: PlayerTokens.speedMax,
            divisions: divisions,
            label: l.playerSpeedOption(speedText(_v)),
            semanticFormatterCallback: (double v) =>
                l.playerSpeedOption(speedText(v)),
            onChanged: _set,
          ),
        ],
      ),
    );
  }
}
