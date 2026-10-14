/// Reels mute control. Output levels belong to the phone's volume buttons.
library;

import 'package:flutter/material.dart';

import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import 'reels_chrome.dart';

class ReelsVolumePill extends StatelessWidget {
  const ReelsVolumePill({
    super.key,
    required this.muted,
    required this.onToggleMute,
  });

  final bool muted;
  final VoidCallback onToggleMute;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    return SizedBox.square(
      dimension: StashTokens.minTouchTarget,
      child: Stack(
        alignment: AlignmentDirectional.centerStart,
        children: <Widget>[
          Container(
            key: const ValueKey<String>('reels-volume'),
            width: ReelsLook.speaker,
            height: ReelsLook.pillHeight,
            decoration: BoxDecoration(
              color: ReelsLook.pill,
              borderRadius: BorderRadius.circular(ReelsLook.pillHeight / 2),
              border: Border.all(color: ReelsLook.pillBorder),
            ),
          ),
          StashPressable(
            key: const ValueKey<String>('reels-volume-speaker'),
            onTap: onToggleMute,
            semanticLabel: muted ? l.reelsUnmute : l.reelsMute,
            toggled: muted,
            excludeSemantics: true,
            tooltip: muted ? l.reelsUnmute : l.reelsMute,
            showStateLayer: false,
            borderRadius: const BorderRadius.all(
              Radius.circular(StashTokens.minTouchTarget / 2),
            ),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: SizedBox.square(
                dimension: ReelsLook.speaker,
                child: Icon(
                  muted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                  key: const ValueKey<String>('reels-volume-icon'),
                  size: ReelsLook.speakerIcon,
                  color: ReelsLook.onMedia,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
