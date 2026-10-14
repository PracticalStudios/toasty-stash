import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/result.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../../connection/auth_recovery.dart';
import '../domain/live_feed.dart';

/// Readable width for the admin pages (ADAPTIVE-LAYOUT-SPEC §3 forms).
const double adminMaxWidth = 640;

/// At or above this pane width, list and detail sit side by side
/// (tablet mockup §13; under it the detail replaces the list).
const double adminSplitWidth = 600;

/// Width of the list next to a job's detail (tablet mockup §13: 320).
const double adminJobListWidth = 320;

/// Width of the line detail next to the log list (tablet mockup §13: 300).
const double adminLogDetailWidth = 300;

/// One-line health of a live view: live, polling, or connecting, plus
/// Refresh (tablet mockup states: "live updates stopped, checking every N
/// s"). D57.7–8: an unreachable server reads as "Connecting", never as
/// offline; the feed retries by itself.
class LiveStatusStrip extends StatelessWidget {
  const LiveStatusStrip({
    super.key,
    required this.status,
    required this.pollSeconds,
    required this.onRefresh,
  });

  final LiveStatus status;
  final int pollSeconds;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    // D212: while connecting, an animated waiting mark stands in for the word
    // (icon null, text null); the word stays as the mark's screen-reader label.
    final (IconData? icon, Color color, String? text) = switch (status) {
      LiveStatus(retrying: true) ||
      LiveStatus(offline: true) => (null, p.textMuted, null),
      LiveStatus(failure: Failure()) => (
        Icons.warning_amber_rounded,
        p.dangerInk,
        l.adminLiveError,
      ),
      LiveStatus(source: LiveSource.live) => (
        Icons.circle,
        p.success,
        l.adminLiveOn,
      ),
      LiveStatus(source: LiveSource.polling) => (
        Icons.schedule_rounded,
        p.queued,
        l.adminLivePolling(pollSeconds),
      ),
      _ => (null, p.textMuted, null),
    };
    return Semantics(
      container: true,
      liveRegion: true,
      child: Padding(
        key: const ValueKey<String>('admin-live-status'),
        padding: const EdgeInsetsDirectional.fromSTEB(
          StashTokens.space4,
          StashTokens.space1,
          StashTokens.space1,
          StashTokens.space1,
        ),
        child: Row(
          children: <Widget>[
            if (icon == null)
              StashSpinner(
                size: StashTokens.iconXs,
                color: color,
                semanticLabel: l.adminLiveConnecting,
              )
            else
              Icon(
                icon,
                size: icon == Icons.circle
                    ? StashTokens.space3
                    : StashTokens.iconXs,
                color: color,
              ),
            const SizedBox(width: StashTokens.space2),
            Expanded(
              child: text == null
                  ? const SizedBox.shrink()
                  : Text(
                      text,
                      style: Theme.of(context).textTheme.labelMedium
                          ?.copyWith(color: p.textMuted),
                    ),
            ),
            StashIconButton(
              key: const ValueKey<String>('admin-refresh'),
              icon: Icons.refresh_rounded,
              semanticLabel: l.adminRefresh,
              onPressed: onRefresh,
              small: true,
            ),
          ],
        ),
      ),
    );
  }
}

/// The blocking state of a live view before its first answer: loading
/// (also while the server can't be reached, D57.7–8), sign-in rejected,
/// or error. Null when content can show.
Widget? liveBlockingState(
  BuildContext context,
  LiveStatus status, {
  required VoidCallback onRetry,
  required Widget loading,
}) {
  if (status.loaded) return null;
  final AppLocalizations l = AppLocalizations.of(context);
  final Failure? f = status.failure;
  if (f == null) return loading;
  if (isAuthRecoveryFailure(f)) {
    return AuthRecoveryBlock(
      key: const ValueKey<String>('admin-auth'),
      failure: f,
    );
  }
  if (status.offline) {
    return QuietPlaceholder(
      key: const ValueKey<String>('admin-quiet'),
      onRefresh: onRetry,
    );
  }
  return StateBlock(
    key: const ValueKey<String>('admin-error'),
    kind: StateBlockKind.error,
    title: l.adminLoadFailedTitle,
    message: l.adminLoadFailedBody,
    actionLabel: l.settingsRetry,
    onAction: onRetry,
    actionLoading: status.retrying,
    actionLoadingSemanticLabel: l.adminLoading,
  );
}

/// "No server chosen" block.
class AdminNoServer extends StatelessWidget {
  const AdminNoServer({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    return StateBlock(
      key: const ValueKey<String>('admin-no-server'),
      kind: StateBlockKind.empty,
      icon: Icons.dns_outlined,
      title: l.settingsNoServerTitle,
      message: l.settingsNoServerBody,
    );
  }
}

/// Loading placeholder: a few skeleton rows.
class AdminListSkeleton extends StatelessWidget {
  const AdminListSkeleton({super.key, this.rows = 5});
  final int rows;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    return SkeletonRegion(
      key: const ValueKey<String>('admin-loading'),
      semanticLabel: l.adminLoading,
      child: ListView(
        padding: const EdgeInsets.all(StashTokens.space4),
        physics: const NeverScrollableScrollPhysics(),
        children: <Widget>[
          for (int i = 0; i < rows; i++)
            const Padding(
              padding: EdgeInsets.only(bottom: StashTokens.space4),
              child: SkeletonLines(lines: 2),
            ),
        ],
      ),
    );
  }
}

/// "View only" marker with the reason jobs can't be controlled here.
class ViewOnlyNote extends StatelessWidget {
  const ViewOnlyNote({super.key, required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(
            Icons.visibility_outlined,
            size: StashTokens.iconXs,
            color: p.textMuted,
          ),
        ),
        const SizedBox(width: StashTokens.space2),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: p.textMuted),
          ),
        ),
      ],
    );
  }
}

/// Label/value row for details (wraps under the label when narrow or at
/// large text).
class AdminFact extends StatelessWidget {
  const AdminFact({
    super.key,
    required this.label,
    required this.value,
    this.valueKey,
    this.selectable = false,
  });

  final String label;
  final String value;
  final Key? valueKey;
  final bool selectable;

  @override
  Widget build(BuildContext context) {
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    final Widget v = selectable
        ? SelectableText(value, key: valueKey, style: t.bodyMedium)
        : Text(value, key: valueKey, style: t.bodyMedium);
    return Semantics(
      container: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: StashTokens.space4,
          vertical: StashTokens.space3,
        ),
        child: Wrap(
          spacing: StashTokens.space4,
          runSpacing: StashTokens.space1,
          alignment: WrapAlignment.spaceBetween,
          children: <Widget>[
            Text(label, style: t.bodyMedium?.copyWith(color: p.textMuted)),
            v,
          ],
        ),
      ),
    );
  }
}

/// Back link shown above an in-place detail on narrow panes.
class AdminBackLink extends StatelessWidget {
  const AdminBackLink({super.key, required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: StashButton(
      key: const ValueKey<String>('admin-back'),
      label: label,
      icon: Icons.arrow_back_rounded,
      variant: StashButtonVariant.text,
      onPressed: onTap,
    ),
  );
}

/// Pauses a live view while it cannot be seen: the app in the background
/// (battery, D2 continuity: it resumes where it was), and (R32) while
/// another page covers it or its tab is hidden (tickers muted), so a
/// covered Logs or Jobs page stops asking the server every 5 s.
class LiveLifecycle extends StatefulWidget {
  const LiveLifecycle({
    super.key,
    required this.onPause,
    required this.onResume,
    required this.child,
  });

  final VoidCallback onPause;
  final VoidCallback onResume;
  final Widget child;

  @override
  State<LiveLifecycle> createState() => _LiveLifecycleState();
}

class _LiveLifecycleState extends State<LiveLifecycle> {
  late final AppLifecycleListener _listener = AppLifecycleListener(
    onHide: () => _setApp(false),
    onShow: () => _setApp(true),
  );
  bool _appShown = true;

  /// Whether this state paused the view (it starts running).
  bool _paused = false;
  ValueListenable<TickerModeData>? _ticker;

  @override
  void initState() {
    super.initState();
    _listener;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final ValueListenable<TickerModeData> t = TickerMode.getValuesNotifier(
      context,
    );
    if (!identical(t, _ticker)) {
      _ticker?.removeListener(_syncLater);
      _ticker = t;
      t.addListener(_syncLater);
    }
    _syncLater();
  }

  void _setApp(bool shown) {
    _appShown = shown;
    // Showing the app again always resumes (as before R32), unless the
    // view is covered.
    if (shown) _paused = true;
    _sync();
  }

  /// Pause and resume change provider state: never in the middle of a
  /// build.
  void _syncLater() {
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) => _sync());
    } else {
      _sync();
    }
  }

  void _sync() {
    if (!mounted) return;
    final bool want = _appShown && (_ticker?.value.enabled ?? true);
    if (want != _paused) return;
    _paused = !want;
    if (want) {
      widget.onResume();
    } else {
      widget.onPause();
    }
  }

  @override
  void dispose() {
    _ticker?.removeListener(_syncLater);
    _listener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
