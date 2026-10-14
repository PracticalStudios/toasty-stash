import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/theme/tokens.dart';
import '../../../ui/ui.dart';
import 'setup_state.dart';

/// Widest a setup step gets on tablets; phones use the full width.
const double kSetupMaxWidth = 560;

/// Slides the setup steps (owner finding O-F6, MOTION-SPEC push/pop): a
/// step moving forward comes in from the end edge on the sheet curve
/// (420 ms) while the old one leaves toward the start; going back mirrors
/// it (400 ms). Instant under reduced motion. The leaving step ignores
/// taps and gives up focus, so the new step's field can take it.
class SetupStepSwitcher extends StatelessWidget {
  const SetupStepSwitcher({
    super.key,
    required this.step,
    required this.forward,
    required this.child,
  });

  final SetupStep step;
  final bool forward;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final bool reduce = MediaQuery.disableAnimationsOf(context);
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    final double dir = (forward ? 1 : -1) * (rtl ? -1 : 1);
    final ValueKey<SetupStep> current = ValueKey<SetupStep>(step);
    return ClipRect(
      child: AnimatedSwitcher(
        duration: reduce ? Duration.zero : StashTokens.durPush,
        reverseDuration: reduce ? Duration.zero : StashTokens.durPop,
        layoutBuilder: (Widget? now, List<Widget> previous) =>
            Stack(fit: StackFit.expand, children: <Widget>[...previous, ?now]),
        // A new builder each build re-wraps the leaving step too, so it
        // always leaves opposite to the direction of this move.
        transitionBuilder: (Widget child, Animation<double> animation) {
          final bool incoming = child.key == current;
          final Animation<double> curved = CurvedAnimation(
            parent: animation,
            curve: StashTokens.easeSheet,
          );
          return IgnorePointer(
            ignoring: !incoming,
            child: ExcludeFocus(
              excluding: !incoming,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: Offset(incoming ? dir : -dir, 0),
                  end: Offset.zero,
                ).animate(curved),
                child: child,
              ),
            ),
          );
        },
        child: KeyedSubtree(key: current, child: child),
      ),
    );
  }
}

/// One setup step: a large heading, a short helper line, the step's
/// content, the inline problem, and the actions (one primary button at the
/// end, an optional secondary one before it).
class SetupStepPage extends StatelessWidget {
  const SetupStepPage({
    super.key,
    this.icon,
    this.leading,
    required this.title,
    required this.children,
    this.help,
    this.problem,
    this.problemAction,
    this.primaryLabel,
    this.primaryKey,
    this.onPrimary,
    this.primaryLoading = false,
    this.secondaryLabel,
    this.secondaryKey,
    this.onSecondary,
    this.enterFocusNode,
  });

  /// Large state icon above the heading (older steps).
  final IconData? icon;

  /// Shown above the heading instead of an icon: the connect screen's
  /// address summary with "Change" (D51.1).
  final Widget? leading;
  final String title;
  final String? help;
  final List<Widget> children;

  /// Inline problem text, in plain words.
  final String? problem;

  /// A fix button shown with [problem].
  final Widget? problemAction;

  final String? primaryLabel;
  final Key? primaryKey;
  final VoidCallback? onPrimary;
  final bool primaryLoading;
  final String? secondaryLabel;
  final Key? secondaryKey;
  final VoidCallback? onSecondary;

  /// Steps without a text field: this node takes focus, and Enter on it
  /// runs the primary action.
  final FocusNode? enterFocusNode;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    Widget page = ListView(
      padding: const EdgeInsets.fromLTRB(
        StashTokens.space5,
        StashTokens.space5,
        StashTokens.space5,
        StashTokens.space6,
      ),
      children: <Widget>[
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: kSetupMaxWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (leading != null) ...<Widget>[
                  leading!,
                  const SizedBox(height: StashTokens.space5),
                ] else if (icon != null) ...<Widget>[
                  Icon(
                    icon,
                    size: StashTokens.iconState,
                    color: StashPalette.of(context).action,
                  ),
                  const SizedBox(height: StashTokens.space4),
                ],
                Semantics(
                  header: true,
                  child: Text(title, style: text.headlineSmall),
                ),
                if (help != null) ...<Widget>[
                  const SizedBox(height: StashTokens.space2),
                  Text(
                    help!,
                    style: text.bodyMedium?.copyWith(
                      color: StashPalette.of(context).textMuted,
                    ),
                  ),
                ],
                const SizedBox(height: StashTokens.space5),
                ...children,
                if (problem != null)
                  SetupInlineProblem(text: problem!, action: problemAction),
                const SizedBox(height: StashTokens.space5),
                _Actions(page: this),
              ],
            ),
          ),
        ),
      ],
    );
    final FocusNode? node = enterFocusNode;
    if (node != null && onPrimary != null) {
      page = CallbackShortcuts(
        bindings: <ShortcutActivator, VoidCallback>{
          const SingleActivator(LogicalKeyboardKey.enter): onPrimary!,
          const SingleActivator(LogicalKeyboardKey.numpadEnter): onPrimary!,
        },
        child: Focus(focusNode: node, child: page),
      );
    }
    return page;
  }
}

class _Actions extends StatelessWidget {
  const _Actions({required this.page});

  final SetupStepPage page;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.end,
    spacing: StashTokens.space3,
    runSpacing: StashTokens.space2,
    children: <Widget>[
      if (page.secondaryLabel != null)
        StashButton(
          key: page.secondaryKey,
          label: page.secondaryLabel!,
          variant: StashButtonVariant.text,
          onPressed: page.onSecondary,
        ),
      if (page.primaryLabel != null)
        StashButton(
          key: page.primaryKey,
          label: page.primaryLabel!,
          variant: StashButtonVariant.filled,
          loading: page.primaryLoading,
          onPressed: page.onPrimary,
        ),
    ],
  );
}

/// A problem on the step that caused it, read out when it appears.
class SetupInlineProblem extends StatelessWidget {
  const SetupInlineProblem({super.key, required this.text, this.action});

  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final TextTheme theme = Theme.of(context).textTheme;
    return Semantics(
      key: const ValueKey<String>('setup-problem'),
      container: true,
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.only(top: StashTokens.space3),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(
                  Icons.error_outline_rounded,
                  size: StashTokens.iconSm,
                  color: StashPalette.of(context).dangerInk,
                ),
                const SizedBox(width: StashTokens.space2),
                Expanded(
                  child: Text(
                    text,
                    style: theme.bodyMedium?.copyWith(
                      color: StashPalette.of(context).dangerInk,
                    ),
                  ),
                ),
              ],
            ),
            if (action != null)
              Padding(
                padding: const EdgeInsetsDirectional.only(
                  start: StashTokens.space5,
                  top: StashTokens.space1,
                ),
                child: action,
              ),
          ],
        ),
      ),
    );
  }
}

/// A persistent warning line (unencrypted connection allowed, E12).
class SetupWarningLine extends StatelessWidget {
  const SetupWarningLine({super.key, required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: StashTokens.space3),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(
          icon,
          size: StashTokens.iconXs,
          color: StashPalette.of(context).queued,
        ),
        const SizedBox(width: StashTokens.space2),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: StashPalette.of(context).queued),
          ),
        ),
      ],
    ),
  );
}
