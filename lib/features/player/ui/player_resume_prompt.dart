/// Resume prompt for a partly watched scene (owner finding O-F35, D41.1;
/// player mockup "Proposed blend" `.resume` card): a small card over the
/// bottom of the poster, before playback starts, with "Continue from
/// mm:ss" and "Start from beginning" and a "Don't ask again" tick box.
/// Non-blocking: no barrier, Back still closes the player.
///
/// Shown only for entries that ask for it (Browse, Home, search, detail
/// shelves); Reels, Feed and queue / auto-advance never prompt. The
/// "Resume behavior" setting is the single source of truth: the tick box
/// only writes it.
library;

import 'package:flutter/material.dart';

import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../scene/ui/scene_format.dart';
import 'player_tokens.dart';

/// Whether a scene with resume point [resume] counts as partly watched:
/// past the start and before the server's "treat as finished" share
/// [clearPercent] of [durationSeconds] (unknown duration: any point past
/// the start). O(1).
bool isPartlyWatched({
  required Duration resume,
  required double? durationSeconds,
  required int clearPercent,
}) {
  if (resume <= Duration.zero) return false;
  final double? d = durationSeconds;
  if (d == null || d <= 0) return true;
  return resume.inMilliseconds < d * 1000 * clearPercent / 100;
}

class PlayerResumePrompt extends StatefulWidget {
  const PlayerResumePrompt({
    super.key,
    required this.resumeAt,
    required this.durationSeconds,
    required this.onChoose,
    this.compact = false,
  });

  /// On the embedded video (portrait): no watched-share bar and a tighter
  /// card (mockup `.screen:not(.wide) .resume`); it scrolls rather than
  /// overflow at large text sizes.
  final bool compact;

  static const Key cardKey = ValueKey<String>('player-resume-prompt');
  static const Key continueKey = ValueKey<String>('player-resume-continue');
  static const Key startOverKey = ValueKey<String>('player-resume-start');
  static const Key dontAskKey = ValueKey<String>('player-resume-dont-ask');

  /// The resume point offered.
  final Duration resumeAt;

  /// Scene length, for the watched-share bar (null: no bar).
  final double? durationSeconds;

  /// The choice: continue (true) or start over (false), and whether
  /// "Don't ask again" was ticked.
  final void Function(bool continueWatching, bool dontAskAgain) onChoose;

  @override
  State<PlayerResumePrompt> createState() => _PlayerResumePromptState();
}

class _PlayerResumePromptState extends State<PlayerResumePrompt> {
  bool _dontAsk = false;
  bool _chosen = false;

  void _choose(bool continueWatching) {
    if (_chosen) return;
    _chosen = true;
    widget.onChoose(continueWatching, _dontAsk);
  }

  void _toggle() => setState(() => _dontAsk = !_dontAsk);

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    final String at = SceneFormat.duration(
      widget.resumeAt.inMilliseconds / 1000,
    );
    final double? dur = widget.durationSeconds;
    final double? share = dur == null || dur <= 0
        ? null
        : (widget.resumeAt.inMilliseconds / 1000 / dur).clamp(0.0, 1.0);

    // One 48 dp target for the box and its label; announced as a checkbox
    // with its label and state.
    final Widget tick = MergeSemantics(
      child: InkWell(
        key: PlayerResumePrompt.dontAskKey,
        borderRadius: const BorderRadius.all(
          Radius.circular(StashTokens.radiusSm),
        ),
        onTap: _toggle,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: StashTokens.minTouchTarget,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Checkbox(value: _dontAsk, onChanged: (bool? _) => _toggle()),
              Flexible(
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(
                    end: StashTokens.space2,
                  ),
                  child: Text(
                    l.playerResumeDontAsk,
                    style: t.bodyMedium?.copyWith(color: p.textPrimary),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    final Widget card = Container(
      key: PlayerResumePrompt.cardKey,
      constraints: const BoxConstraints(maxWidth: PlayerTokens.resumeCardWidth),
      padding: const EdgeInsetsDirectional.fromSTEB(
        StashTokens.space4,
        StashTokens.space3,
        StashTokens.space3,
        StashTokens.space1,
      ),
      decoration: BoxDecoration(
        color: p.raised,
        borderRadius: const BorderRadius.all(
          Radius.circular(StashTokens.radiusLg),
        ),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: StashTokens.overlayScrim,
            blurRadius: StashTokens.space5,
            offset: Offset(0, StashTokens.space2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Semantics(
            header: true,
            child: Text(
              l.playerResumeTitle,
              style: t.titleSmall?.copyWith(color: p.textPrimary),
            ),
          ),
          if (share != null && !widget.compact) ...<Widget>[
            const SizedBox(height: StashTokens.space2),
            ExcludeSemantics(
              child: ClipRRect(
                borderRadius: const BorderRadius.all(
                  Radius.circular(PlayerTokens.resumeBarHeight),
                ),
                child: LinearProgressIndicator(
                  value: share,
                  minHeight: PlayerTokens.resumeBarHeight,
                  color: p.action,
                  backgroundColor: p.outlineVariant,
                ),
              ),
            ),
          ],
          SizedBox(
            height: widget.compact ? StashTokens.space2 : StashTokens.space3,
          ),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: StashTokens.space2,
            runSpacing: StashTokens.space2,
            children: <Widget>[
              StashButton(
                key: PlayerResumePrompt.startOverKey,
                label: l.playerResumeStartOver,
                icon: Icons.replay_rounded,
                onPressed: () => _choose(false),
              ),
              StashButton(
                key: PlayerResumePrompt.continueKey,
                label: l.playerResumeContinueFrom(at),
                icon: Icons.play_arrow_rounded,
                variant: StashButtonVariant.filled,
                autofocus: true,
                onPressed: () => _choose(true),
              ),
            ],
          ),
          Align(alignment: AlignmentDirectional.centerStart, child: tick),
        ],
      ),
    );

    final Duration enter = StashMotion.of(context, PlayerTokens.controlsFade);
    return SafeArea(
      minimum: EdgeInsets.all(
        widget.compact ? StashTokens.space2 : StashTokens.space3,
      ),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: SingleChildScrollView(
          reverse: true,
          child: Semantics(
            container: true,
            liveRegion: true,
            explicitChildNodes: true,
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: 1),
              duration: enter,
              curve: StashTokens.easeSheet,
              builder: (BuildContext context, double v, Widget? child) =>
                  Opacity(
                    opacity: v,
                    child: Transform.translate(
                      offset: Offset(0, (1 - v) * PlayerTokens.resumeRise),
                      child: child,
                    ),
                  ),
              child: card,
            ),
          ),
        ),
      ),
    );
  }
}
