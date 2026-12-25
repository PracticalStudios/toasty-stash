import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/tokens.dart';
import '../../../data/models/admin/server_activity.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../domain/admin_format.dart';
import '../domain/log_buffer.dart';
import '../state/admin_providers.dart';
import 'admin_parts.dart';

/// Levels offered as filters, lowest first.
const List<ServerLogLevel> _levels = <ServerLogLevel>[
  ServerLogLevel.trace,
  ServerLogLevel.debug,
  ServerLogLevel.info,
  ServerLogLevel.progress,
  ServerLogLevel.warning,
  ServerLogLevel.error,
];

String logLevelLabel(AppLocalizations l, ServerLogLevel v) => switch (v) {
  ServerLogLevel.trace => l.adminLogLevelTrace,
  ServerLogLevel.debug => l.adminLogLevelDebug,
  ServerLogLevel.info => l.adminLogLevelInfo,
  ServerLogLevel.progress => l.adminLogLevelProgress,
  ServerLogLevel.warning => l.adminLogLevelWarning,
  ServerLogLevel.error => l.adminLogLevelError,
  ServerLogLevel.unknown => l.adminLogLevelUnknown,
};

Color logLevelColor(StashPalette p, ServerLogLevel v) => switch (v) {
  ServerLogLevel.error => p.dangerInk,
  ServerLogLevel.warning => p.queued,
  ServerLogLevel.progress => p.accentText,
  ServerLogLevel.info || ServerLogLevel.unknown => p.textPrimary,
  ServerLogLevel.trace || ServerLogLevel.debug => p.textMuted,
};

/// One line as plain text (copy).
String logLineText(String locale, ServerLogLine line) =>
    '${formatDateTime(locale, line.time)} '
    '${line.level.name.toUpperCase()} ${line.message}';

/// Live server log (H2): level filter, text filter, follow new lines with
/// pause, copy, clear view. Read only.
///
/// Per build the shown list is filtered from the kept lines: O(B · M)
/// with B ≤ 1,000 lines and M the message length; memory O(B) for the
/// filtered list.
class LogsView extends ConsumerWidget {
  const LogsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final LogsState state = ref.watch(logsControllerProvider);
    final LogsController ctrl = ref.read(logsControllerProvider.notifier);
    final int pollSeconds = ref
        .watch(liveFeedTimingProvider)
        .pollEvery
        .inSeconds;
    if (state.availability == AdminAvailability.noServer) {
      return const AdminNoServer();
    }
    if (state.availability == AdminAvailability.starting) {
      return const AdminListSkeleton();
    }
    final Widget? blocking = liveBlockingState(
      context,
      state.status,
      onRetry: ctrl.refresh,
      loading: const AdminListSkeleton(),
    );
    final Widget strip = LiveStatusStrip(
      status: state.status,
      pollSeconds: pollSeconds,
      onRefresh: ctrl.refresh,
    );
    return LiveLifecycle(
      onPause: ctrl.pause,
      onResume: ctrl.resume,
      // D182 Q2 A: loading, sign-in, error and the lines crossfade. The
      // pane's key sits on the swap, so the page is one 'admin-logs' while
      // its states fade.
      child: StashStateSwap(
        key: const ValueKey<String>('admin-logs'),
        phase: blocking == null
            ? 'logs-content'
            : blocking.key ?? 'logs-loading',
        child: blocking != null
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  strip,
                  const Divider(height: 1),
                  Expanded(child: blocking),
                ],
              )
            : _LogsBody(state: state, strip: strip),
      ),
    );
  }
}

class _LogsBody extends ConsumerStatefulWidget {
  const _LogsBody({required this.state, required this.strip});
  final LogsState state;
  final Widget strip;

  @override
  ConsumerState<_LogsBody> createState() => _LogsBodyState();
}

class _LogsBodyState extends ConsumerState<_LogsBody> {
  final ScrollController _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _followToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      _scroll.jumpTo(_scroll.position.maxScrollExtent);
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final LogViewSettings view = ref.watch(logViewSettingsProvider);
    final String q = view.query.trim().toLowerCase();
    final List<LogRecord> shown = <LogRecord>[
      for (final LogRecord r in widget.state.records)
        if (view.shows(r, q)) r,
    ];
    if (view.follow && !view.paused) _followToEnd();
    final int? selSeq = ref.watch(selectedLogProvider);
    LogRecord? selected;
    if (selSeq != null) {
      for (final LogRecord r in widget.state.records) {
        if (r.seq == selSeq) selected = r;
      }
    }
    void select(int? seq) => ref.read(selectedLogProvider.notifier).select(seq);

    final Widget empty = StateBlock(
      key: const ValueKey<String>('admin-logs-empty'),
      kind: StateBlockKind.empty,
      icon: Icons.receipt_long_outlined,
      title: widget.state.records.isEmpty
          ? l.adminLogEmptyTitle
          : l.adminLogNoMatchTitle,
      message: widget.state.records.isEmpty
          ? l.adminLogEmptyBody
          : l.adminLogNoMatchBody,
    );

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) {
        final bool split = c.maxWidth >= adminSplitWidth;
        // Short panes (landscape phone): the status and toolbar scroll
        // away with the lines instead of taking most of the height.
        final bool shortPane = c.maxHeight < 420;
        final Widget toolbar = _LogToolbar(
          state: widget.state,
          shownCount: shown.length,
          onCopy: () => _copy(context, shown),
        );

        if (!split && selected != null) {
          return PopScope(
            canPop: false,
            onPopInvokedWithResult: (bool didPop, Object? _) {
              if (!didPop) select(null);
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (!shortPane) ...<Widget>[
                  widget.strip,
                  const Divider(height: 1),
                ],
                AdminBackLink(
                  label: l.adminBackToLogs,
                  onTap: () => select(null),
                ),
                Expanded(child: LogLineDetail(record: selected)),
              ],
            ),
          );
        }

        final Widget list = _LogList(
          controller: _scroll,
          records: shown,
          selectedSeq: selected?.seq,
          onSelect: select,
          empty: empty,
          header: shortPane
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    widget.strip,
                    toolbar,
                    const Divider(height: 1),
                  ],
                )
              : null,
        );
        final Widget content = split
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Expanded(child: list),
                  const VerticalDivider(width: 1),
                  SizedBox(
                    width: adminLogDetailWidth,
                    child: selected == null
                        ? Center(
                            key: const ValueKey<String>('admin-log-hint'),
                            child: Padding(
                              padding: const EdgeInsets.all(StashTokens.space4),
                              child: Text(
                                l.adminLogSelectHint,
                                textAlign: TextAlign.center,
                              ),
                            ),
                          )
                        : LogLineDetail(record: selected),
                  ),
                ],
              )
            : list;
        if (shortPane) return content;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            widget.strip,
            toolbar,
            const Divider(height: 1),
            Expanded(child: content),
          ],
        );
      },
    );
  }

  Future<void> _copy(BuildContext context, List<LogRecord> shown) async {
    final AppLocalizations l = AppLocalizations.of(context);
    final String locale = Localizations.localeOf(context).toString();
    await Clipboard.setData(
      ClipboardData(
        text: shown
            .map((LogRecord r) => logLineText(locale, r.line))
            .join('\n'),
      ),
    );
    if (context.mounted) {
      showStashToast(context, message: l.adminLogCopied(shown.length));
    }
  }
}

class _LogToolbar extends ConsumerStatefulWidget {
  const _LogToolbar({
    required this.state,
    required this.shownCount,
    required this.onCopy,
  });

  final LogsState state;
  final int shownCount;
  final VoidCallback onCopy;

  @override
  ConsumerState<_LogToolbar> createState() => _LogToolbarState();
}

class _LogToolbarState extends ConsumerState<_LogToolbar> {
  late final TextEditingController _query = TextEditingController(
    text: ref.read(logViewSettingsProvider).query,
  );

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final LogViewSettings view = ref.watch(logViewSettingsProvider);
    final LogViewSettingsController set = ref.read(
      logViewSettingsProvider.notifier,
    );
    final int hiddenNew = view.paused
        ? widget.state.records
              .where((LogRecord r) => r.seq > view.pausedAtSeq!)
              .length
        : 0;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        StashTokens.space4,
        StashTokens.space1,
        StashTokens.space4,
        StashTokens.space2,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SingleChildScrollView(
            key: const ValueKey<String>('admin-log-levels'),
            scrollDirection: Axis.horizontal,
            child: Row(
              children: <Widget>[
                for (final ServerLogLevel v in _levels)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(
                      end: StashTokens.space2,
                    ),
                    child: StashChip(
                      key: ValueKey<String>('admin-log-level-${v.name}'),
                      label: logLevelLabel(l, v),
                      selected: view.levels.contains(v),
                      small: true,
                      onSelected: (_) => set.toggleLevel(v),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: StashTokens.space2),
          Wrap(
            spacing: StashTokens.space1,
            runSpacing: StashTokens.space1,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 360, minWidth: 180),
                child: IntrinsicWidth(
                  child: TextField(
                    key: const ValueKey<String>('admin-log-search'),
                    controller: _query,
                    onChanged: set.setQuery,
                    decoration: InputDecoration(
                      isDense: true,
                      prefixIcon: const Icon(Icons.search),
                      hintText: l.adminLogSearchHint,
                      suffixIcon: view.query.isEmpty
                          ? null
                          : IconButton(
                              tooltip: l.adminLogSearchClear,
                              icon: const Icon(Icons.close),
                              onPressed: () {
                                _query.clear();
                                set.setQuery('');
                              },
                            ),
                    ),
                  ),
                ),
              ),
              StashIconButton(
                key: const ValueKey<String>('admin-log-follow'),
                icon: Icons.vertical_align_bottom_rounded,
                semanticLabel: l.adminLogFollow,
                selected: view.follow,
                onPressed: () => set.setFollow(!view.follow),
              ),
              if (view.paused)
                StashButton(
                  key: const ValueKey<String>('admin-log-resume'),
                  label: hiddenNew > 0
                      ? l.adminLogResumeNew(hiddenNew)
                      : l.adminLogResume,
                  icon: Icons.play_arrow_rounded,
                  size: StashButtonSize.small,
                  variant: StashButtonVariant.tonal,
                  onPressed: set.resume,
                )
              else
                StashIconButton(
                  key: const ValueKey<String>('admin-log-pause'),
                  icon: Icons.pause_rounded,
                  semanticLabel: l.adminLogPause,
                  onPressed: () => set.pauseAt(widget.state.lastSeq),
                ),
              StashIconButton(
                key: const ValueKey<String>('admin-log-copy'),
                icon: Icons.copy_rounded,
                semanticLabel: l.adminLogCopy,
                onPressed: widget.shownCount == 0 ? null : widget.onCopy,
              ),
              StashIconButton(
                key: const ValueKey<String>('admin-log-clear'),
                icon: Icons.clear_all_rounded,
                semanticLabel: l.adminLogClear,
                onPressed: widget.state.records.isEmpty
                    ? null
                    : ref.read(logsControllerProvider.notifier).clear,
              ),
            ],
          ),
          if (view.paused) ...<Widget>[
            const SizedBox(height: StashTokens.space1),
            Text(
              l.adminLogPausedNote,
              key: const ValueKey<String>('admin-log-paused'),
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: StashPalette.of(context).textMuted),
            ),
          ],
        ],
      ),
    );
  }
}

class _LogList extends StatelessWidget {
  const _LogList({
    required this.controller,
    required this.records,
    required this.selectedSeq,
    required this.onSelect,
    required this.empty,
    this.header,
  });

  final ScrollController controller;
  final List<LogRecord> records;
  final int? selectedSeq;
  final ValueChanged<int?> onSelect;

  /// Shown instead of lines when none match.
  final Widget empty;

  /// Scrolls with the lines (short panes).
  final Widget? header;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final TextTheme t = Theme.of(context).textTheme;
    final String locale = Localizations.localeOf(context).toString();
    return Scrollbar(
      controller: controller,
      child: CustomScrollView(
        key: const ValueKey<String>('admin-log-list'),
        controller: controller,
        slivers: <Widget>[
          if (header != null) SliverToBoxAdapter(child: header),
          if (records.isEmpty)
            StashSliverStateFade(
              key: const ValueKey<String>('admin-logs-empty-fade'),
              sliver: SliverFillRemaining(child: empty),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.only(bottom: StashTokens.space3),
              sliver: SliverList.builder(
                itemCount: records.length,
                itemBuilder: (BuildContext context, int i) {
                  final LogRecord r = records[i];
                  final Color levelInk = logLevelColor(p, r.line.level);
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      if (r.gapBefore)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: StashTokens.space4,
                            vertical: StashTokens.space1,
                          ),
                          child: Text(
                            l.adminLogGap,
                            key: ValueKey<String>('admin-log-gap-${r.seq}'),
                            style: t.labelSmall?.copyWith(color: p.queued),
                          ),
                        ),
                      Material(
                        color: r.seq == selectedSeq
                            ? p.actionSoft
                            : Colors.transparent,
                        child: InkWell(
                          key: ValueKey<String>('admin-log-${r.seq}'),
                          onTap: () => onSelect(r.seq),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              minHeight: StashTokens.minTouchTarget,
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: StashTokens.space4,
                                vertical: StashTokens.space1,
                              ),
                              child: Text.rich(
                                TextSpan(
                                  children: <InlineSpan>[
                                    TextSpan(
                                      text:
                                          '${formatClockTime(locale, r.line.time)}  ',
                                      style: TextStyle(color: p.textMuted),
                                    ),
                                    TextSpan(
                                      text:
                                          '${logLevelLabel(l, r.line.level)}  ',
                                      style: TextStyle(
                                        color: levelInk,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    TextSpan(text: r.line.message),
                                  ],
                                ),
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                style: t.bodySmall,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

/// A whole log line with Copy.
class LogLineDetail extends StatelessWidget {
  const LogLineDetail({super.key, required this.record});
  final LogRecord record;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final String locale = Localizations.localeOf(context).toString();
    final ServerLogLine line = record.line;
    return ListView(
      key: ValueKey<String>('admin-log-detail-${record.seq}'),
      padding: const EdgeInsets.only(bottom: StashTokens.space4),
      children: <Widget>[
        AdminFact(
          label: l.adminLogTime,
          value: formatDateTime(locale, line.time),
        ),
        AdminFact(label: l.adminLogLevel, value: logLevelLabel(l, line.level)),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            StashTokens.space4,
            StashTokens.space3,
            StashTokens.space4,
            StashTokens.space2,
          ),
          child: Text(
            l.adminLogMessage,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: p.textMuted),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: StashTokens.space4),
          child: SelectableText(
            line.message,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(StashTokens.space4),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: StashButton(
              key: const ValueKey<String>('admin-log-copy-line'),
              label: l.adminLogCopyLine,
              icon: Icons.copy_rounded,
              variant: StashButtonVariant.outline,
              onPressed: () async {
                await Clipboard.setData(
                  ClipboardData(text: logLineText(locale, line)),
                );
                if (context.mounted) {
                  showStashToast(context, message: l.adminLogLineCopied);
                }
              },
            ),
          ),
        ),
      ],
    );
  }
}
