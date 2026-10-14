import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../../app/theme/tokens.dart';
import '../buttons/stash_button.dart';

/// Kind of a [StateBlock]; picks the default icon and announcement.
enum StateBlockKind { empty, error, offline }

/// Empty / error / offline block with an optional recovery action
/// (prototype `.state-block`; tablet `stateBlock()`): icon at half
/// opacity, title, message, button.
///
/// * empty — folder glyph; action is optional (for example "Clear
///   filters").
/// * error — warning glyph in danger ink; action is usually Retry with the
///   refresh icon. Announced as a live region so the failure is heard.
/// * offline — the server can't be reached and nothing is saved to show.
///   D57.7–8: no connectivity wording at all; the block renders as a
///   quiet, still placeholder ([QuietPlaceholder]) that a pull refreshes
///   ([onAction]); [title] and [message] are not shown. The session's
///   quiet retry reloads the page when the server answers.
///
/// Text is centered and capped at a readable width; when the parent has a
/// bounded height the block scrolls instead of overflowing at 200% text.
/// [compact] drops the icon and vertical padding for inline use (a shelf
/// that failed).
class StateBlock extends StatelessWidget {
  const StateBlock({
    super.key,
    required this.kind,
    required this.title,
    this.message,
    this.icon,
    this.actionLabel,
    this.onAction,
    this.actionIcon,
    this.actionLoading = false,
    this.actionLoadingSemanticLabel,
    this.compact = false,
  });

  final StateBlockKind kind;
  final String title;
  final String? message;

  /// Overrides the kind's glyph.
  final IconData? icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  /// Defaults to refresh for errors and offline, none for empty.
  final IconData? actionIcon;

  /// Retry in flight.
  final bool actionLoading;
  final String? actionLoadingSemanticLabel;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    if (kind == StateBlockKind.offline) {
      return QuietPlaceholder(onRefresh: onAction, compact: compact);
    }
    final StashPalette p = StashPalette.of(context);
    final TextTheme texts = Theme.of(context).textTheme;
    final IconData glyph =
        icon ??
        switch (kind) {
          StateBlockKind.empty => Icons.folder_open_rounded,
          StateBlockKind.error => Icons.warning_amber_rounded,
          StateBlockKind.offline => Icons.cloud_off_rounded,
        };
    final Color glyphColor = kind == StateBlockKind.error
        ? p.dangerInk
        : p.textMuted;
    final IconData? buttonIcon =
        actionIcon ??
        (kind == StateBlockKind.empty ? null : Icons.refresh_rounded);

    final Widget content = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: StashTokens.readableMaxWidth),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (!compact) ...<Widget>[
            Opacity(
              opacity: StashTokens.stateIconOpacity,
              child: Icon(
                glyph,
                size: StashTokens.iconState,
                color: glyphColor,
              ),
            ),
            const SizedBox(height: StashTokens.space2),
          ],
          Semantics(
            header: true,
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: (texts.titleMedium ?? const TextStyle()).copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (message != null) ...<Widget>[
            const SizedBox(height: StashTokens.space2),
            Text(
              message!,
              textAlign: TextAlign.center,
              style: (texts.bodyMedium ?? const TextStyle()).copyWith(
                color: p.textMuted,
              ),
            ),
          ],
          if (actionLabel != null) ...<Widget>[
            const SizedBox(height: StashTokens.space4),
            StashButton(
              label: actionLabel!,
              onPressed: onAction,
              icon: buttonIcon,
              variant: StashButtonVariant.filled,
              loading: actionLoading,
              loadingSemanticLabel: actionLoadingSemanticLabel,
            ),
          ],
        ],
      ),
    );

    final EdgeInsets pad = EdgeInsets.all(
      compact ? StashTokens.space4 : StashTokens.space6,
    );
    final Widget block = Semantics(
      container: true,
      liveRegion: kind != StateBlockKind.empty,
      child: content,
    );

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) {
        if (!c.hasBoundedHeight) {
          return Padding(
            padding: pad,
            child: Center(child: block),
          );
        }
        return SingleChildScrollView(
          padding: pad,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: (c.maxHeight - pad.vertical).clamp(0, double.infinity),
              minWidth: (c.maxWidth - pad.horizontal).clamp(0, double.infinity),
            ),
            child: Center(child: block),
          ),
        );
      },
    );
  }
}

/// What a page shows when the server can't be reached and nothing is
/// saved (D57.7–8): still skeleton blocks, no words, no icon. Where the
/// parent has a bounded height it scrolls, so a pull runs [onRefresh].
/// Still (not breathing): it can stay up for a long time, and a still
/// placeholder costs no frames.
class QuietPlaceholder extends StatelessWidget {
  const QuietPlaceholder({super.key, this.onRefresh, this.compact = false});

  final VoidCallback? onRefresh;

  /// One short row (an inline shelf) instead of a page of blocks.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final Color tone = StashPalette.of(context).skeleton;
    Widget bar(double widthFactor, double height) => FractionallySizedBox(
      widthFactor: widthFactor,
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: tone,
          borderRadius: BorderRadius.circular(StashTokens.radiusSm),
        ),
      ),
    );
    final Widget blocks = ExcludeSemantics(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: StashTokens.readableMaxWidth,
        ),
        child: Column(
          key: const ValueKey<String>('quiet-placeholder'),
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            for (int i = 0; i < (compact ? 1 : 3); i++) ...<Widget>[
              if (i > 0) const SizedBox(height: StashTokens.space5),
              if (!compact)
                AspectRatio(
                  aspectRatio: 16 / 9,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: tone,
                      borderRadius: BorderRadius.circular(
                        StashTokens.radiusSm,
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: StashTokens.space2),
              bar(1, StashTokens.space3),
              const SizedBox(height: StashTokens.space2),
              bar(0.6, StashTokens.space3),
            ],
          ],
        ),
      ),
    );
    final EdgeInsets pad = EdgeInsets.all(
      compact ? StashTokens.space4 : StashTokens.space5,
    );
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) {
        if (!c.hasBoundedHeight) {
          return Padding(padding: pad, child: blocks);
        }
        final Widget scroll = SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: pad,
          child: Align(alignment: Alignment.topCenter, child: blocks),
        );
        final VoidCallback? refresh = onRefresh;
        if (refresh == null) return scroll;
        return RefreshIndicator(
          onRefresh: () async => refresh(),
          child: scroll,
        );
      },
    );
  }
}

/// Retired offline / reconnecting strip (B9, O10). D57.7–8: the app shows
/// no connectivity messages, so this renders nothing. Kept only so pages
/// still being migrated keep compiling; new code must not use it.
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({
    super.key,
    required this.message,
    this.reconnecting = false,
    this.retryLabel,
    this.onRetry,
  });

  final String message;
  final bool reconnecting;
  final String? retryLabel;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
