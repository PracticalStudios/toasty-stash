import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/session/server_back.dart';
import '../../../app/session/server_capabilities.dart';
import '../../../app/session/session_providers.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/offline/connectivity.dart';
import '../../../core/result.dart';
import '../../../data/connection/stash_server.dart';
import '../../../data/models/settings/server_settings.dart';
import '../../connection/auth_recovery.dart';
import '../../admin/ui/admin_section_view.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/feedback/top_toast.dart';
import '../../edit/ui/toast_anchor.dart' show lastingToastContext;
import '../../../ui/ui.dart' show QuietPlaceholder, StashSpinner;
import '../catalog/setting_definitions.dart';
import '../catalog/settings_catalog.dart';
import '../catalog/settings_strings.dart';
import '../domain/field_values.dart';
import '../prefs/app_preferences.dart';
import '../state/settings_draft.dart';
import '../state/settings_providers.dart';
import 'app_section_view.dart';
import 'dlna_status_panel.dart';
import 'security_panels.dart';
import 'server_field_tile.dart';
import 'settings_text.dart';
import 'stash_box_panel.dart';
import 'support_view.dart';
import 'web_ui_only_groups.dart';

export 'app_section_view.dart'
    show AppSectionView, ClearSearchHistoryTile, ClearVideoStartCacheTile;

/// Readable form width (ADAPTIVE-LAYOUT-SPEC §3: forms ~640).
const double settingsFormMaxWidth = 640;

/// A group of rows under an optional heading.
class SettingsGroupCard extends StatelessWidget {
  const SettingsGroupCard({
    super.key,
    required this.title,
    required this.children,
  });

  /// Null: no heading (the section title says it all).
  final String? title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: StashTokens.space4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (title case final String title)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                StashTokens.space4,
                StashTokens.space2,
                StashTokens.space4,
                StashTokens.space2,
              ),
              child: Semantics(
                header: true,
                child: Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: StashPalette.of(context).textMuted,
                  ),
                ),
              ),
            ),
          Card(
            margin: EdgeInsets.zero,
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                for (int i = 0; i < children.length; i++) ...<Widget>[
                  if (i > 0) const Divider(height: 1),
                  children[i],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Scrollable, width-capped section body that can jump to a setting.
class SettingsSectionScroll extends ConsumerStatefulWidget {
  const SettingsSectionScroll({
    super.key,
    required this.section,
    required this.children,
    required this.anchors,
  });

  final SettingsSectionId section;
  final List<Widget> children;

  /// Field id -> key of the row, for jumps from search.
  final Map<String, GlobalKey> anchors;

  @override
  ConsumerState<SettingsSectionScroll> createState() =>
      _SettingsSectionScrollState();
}

class _SettingsSectionScrollState extends ConsumerState<SettingsSectionScroll> {
  void _jumpIfNeeded(String? target) {
    if (target == null) return;
    final GlobalKey? key = widget.anchors[target];
    if (key == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final BuildContext? c = key.currentContext;
      if (c == null || !mounted) return;
      Scrollable.ensureVisible(
        c,
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : StashTokens.durFade,
        alignment: 0.2,
      );
      ref.read(settingJumpProvider.notifier).done();
    });
  }

  @override
  void initState() {
    super.initState();
    _jumpIfNeeded(ref.read(settingJumpProvider));
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<String?>(settingJumpProvider, (_, String? next) {
      _jumpIfNeeded(next);
    });
    return SingleChildScrollView(
      key: PageStorageKey<String>('settings-detail-${widget.section.name}'),
      padding: const EdgeInsets.symmetric(
        horizontal: StashTokens.space4,
        vertical: StashTokens.space3,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: settingsFormMaxWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: widget.children,
          ),
        ),
      ),
    );
  }
}

/// Detail body of any category.
class SettingsSectionDetail extends StatelessWidget {
  const SettingsSectionDetail({super.key, required this.section});

  final SettingsSectionId section;

  @override
  Widget build(BuildContext context) {
    return switch (sectionDef(section).kind) {
      SectionKind.appLocal => AppSectionView(section: section),
      SectionKind.server => ServerSectionView(section: section),
      SectionKind.admin => AdminSectionView(page: _adminPage(section)),
      SectionKind.support => const SupportView(),
      SectionKind.link => const SizedBox.shrink(),
    };
  }

  static AdminPage _adminPage(SettingsSectionId id) => switch (id) {
    SettingsSectionId.logs => AdminPage.logs,
    SettingsSectionId.statistics => AdminPage.statistics,
    SettingsSectionId.about => AdminPage.about,
    SettingsSectionId.changelog => AdminPage.changelog,
    _ => AdminPage.jobsAndLogs,
  };
}

/// Server category: loading / error / no-server states, the fields as a
/// draft, and the save bar.
class ServerSectionView extends ConsumerStatefulWidget {
  const ServerSectionView({super.key, required this.section});
  final SettingsSectionId section;

  @override
  ConsumerState<ServerSectionView> createState() => _ServerSectionViewState();
}

class _ServerSectionViewState extends ConsumerState<ServerSectionView> {
  final Map<String, GlobalKey> _anchors = <String, GlobalKey>{};

  GlobalKey _anchor(String id) =>
      _anchors.putIfAbsent(id, () => GlobalKey(debugLabel: id));

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final AsyncValue<LoadedServerSettings?> loaded = ref.watch(
      serverSettingsProvider,
    );
    // The previous server's settings (kept by a rebuild, even after a failed
    // load) are no data for the active server.
    final LoadedServerSettings? data = settingsOfActive(
      loaded.value,
      ref.watch(activeServerProvider.select((StashServer? s) => s?.id)),
    );
    if (data == null) {
      if (loaded.error case SettingsLoadError(:final Failure failure)
          when isAuthRecoveryFailure(failure)) {
        // Key revoked or lacking permission mid-session (E13): the one
        // recovery is to edit the active server's sign-in.
        return AuthRecoveryBlock(
          key: const ValueKey<String>('settings-load-auth'),
          failure: failure,
        );
      }
      if (loaded.error case SettingsLoadError(:final Failure failure)
          when isConnectivityFailure(failure)) {
        // D57.7–8: quiet; the server settings load when it answers.
        ref.listen<int>(
          serverBackCountProvider,
          (_, _) => ref.invalidate(serverSettingsProvider),
        );
        return QuietPlaceholder(
          key: const ValueKey<String>('settings-load-quiet'),
          onRefresh: () => ref.invalidate(serverSettingsProvider),
        );
      }
      if (loaded.hasError) {
        return _StateMessage(
          key: const ValueKey<String>('settings-load-error'),
          icon: Icons.cloud_off_outlined,
          title: l.settingsLoadFailedTitle,
          body: l.settingsLoadFailedBody,
          action: FilledButton(
            key: const ValueKey<String>('settings-load-retry'),
            onPressed: () => ref.invalidate(serverSettingsProvider),
            child: Text(l.settingsRetry),
          ),
        );
      }
      if (loaded.isLoading) {
        return const _LoadingSkeleton(
          key: ValueKey<String>('settings-loading'),
        );
      }
      return _StateMessage(
        key: const ValueKey<String>('settings-no-server'),
        icon: Icons.dns_outlined,
        title: l.settingsNoServerTitle,
        body: l.settingsNoServerBody,
      );
    }

    final ServerSettings server = data.settings;
    final bool advanced = ref.watch(showAdvancedSettingsProvider);
    // Watch the draft so validation and cross-field errors follow edits.
    ref.watch(settingsDraftProvider);
    final SettingsDraftController draft = ref.read(
      settingsDraftProvider.notifier,
    );
    final Map<String, FieldError> errors = draft.errorsOf(
      widget.section,
      server,
    );

    final List<Widget> children = <Widget>[
      if (data.partial)
        _Banner(
          icon: Icons.warning_amber_outlined,
          text: l.settingsPartialData,
        ),
      if (loaded.isRefreshing) const LinearProgressIndicator(),
      ..._specialGroupsBefore(l, server),
    ];
    final ServerCapabilities? caps = ref
        .watch(capabilitiesProvider)
        .value
        ?.valueOrNull;
    // D50.8: web-UI-only groups fold into one collapsed part.
    final List<Widget> webOnly = <Widget>[];
    final List<String> webOnlyIds = <String>[];
    for (final String group in settingsGroupOrder) {
      final List<ServerFieldDef> fields = serverFieldsOf(widget.section)
          .where(
            (ServerFieldDef d) =>
                d.group == group &&
                (advanced || !d.advanced) &&
                serverFieldSupported(d, caps),
          )
          .toList();
      if (fields.isEmpty) continue;
      final bool folded = webUiOnlyGroups.contains(group);
      if (folded) webOnlyIds.addAll(fields.map((ServerFieldDef d) => d.id));
      if (!folded && webOnly.isNotEmpty) {
        children.add(_webUiOnly(webOnly, webOnlyIds, errors));
        webOnly.clear();
      }
      (folded ? webOnly : children).add(
        SettingsGroupCard(
          key: ValueKey<String>('settings-group-$group'),
          title: SettingsStrings.groupLabel(l, group),
          children: <Widget>[
            for (final ServerFieldDef d in fields)
              KeyedSubtree(
                key: _anchor(d.id),
                child: ServerFieldTile(
                  def: d,
                  server: server,
                  crossError: _crossOnly(errors, d),
                ),
              ),
          ],
        ),
      );
    }

    if (webOnly.isNotEmpty) {
      children.add(_webUiOnly(webOnly, webOnlyIds, errors));
    }

    return Column(
      children: <Widget>[
        Expanded(
          child: SettingsSectionScroll(
            section: widget.section,
            anchors: _anchors,
            children: children,
          ),
        ),
        SaveBar(section: widget.section, errorCount: errors.length),
      ],
    );
  }

  Widget _webUiOnly(
    List<Widget> groups,
    List<String> ids,
    Map<String, FieldError> errors,
  ) => WebUiOnlyGroups(
    key: const ValueKey<String>('settings-web-ui-only'),
    fieldIds: ids.toSet(),
    // Open while one of its fields has an error to show.
    forceOpen:
        ref
            .read(settingsDraftProvider)
            .showErrorsFor
            .contains(widget.section) &&
        ids.any(errors.containsKey),
    children: List<Widget>.of(groups),
  );

  /// Cross-field errors only (single-field errors are shown by the tile).
  FieldError? _crossOnly(Map<String, FieldError> errors, ServerFieldDef d) {
    final FieldError? e = errors[d.id];
    return switch (e) {
      SpritesOrderError() || BlobsPathError() || Md5NamingError() => e,
      _ => null,
    };
  }

  List<Widget> _specialGroupsBefore(
    AppLocalizations l,
    ServerSettings server,
  ) => switch (widget.section) {
    SettingsSectionId.security => <Widget>[
      SettingsGroupCard(
        title: SettingsStrings.groupLabel(l, 'login'),
        children: const <Widget>[LoginPanel()],
      ),
      SettingsGroupCard(
        title: SettingsStrings.groupLabel(l, 'apiKey'),
        children: const <Widget>[ApiKeyPanel()],
      ),
    ],
    SettingsSectionId.metadataProviders => <Widget>[
      SettingsGroupCard(
        title: SettingsStrings.groupLabel(l, 'stashBoxes'),
        children: <Widget>[StashBoxPanel(boxes: server.stashBoxes)],
      ),
    ],
    SettingsSectionId.services => <Widget>[
      SettingsGroupCard(
        title: SettingsStrings.groupLabel(l, 'dlnaStatus'),
        children: const <Widget>[DlnaStatusPanel()],
      ),
    ],
    _ => const <Widget>[],
  };
}

/// Sticky bar with the unsaved count, Discard and Save; shows the save
/// error and offers Retry. Hidden when nothing is edited in the section.
class SaveBar extends ConsumerWidget {
  const SaveBar({super.key, required this.section, required this.errorCount});

  final SettingsSectionId section;
  final int errorCount;

  static Future<void> save(
    BuildContext context,
    WidgetRef ref,
    SettingsSectionId section,
  ) async {
    final AppLocalizations l = AppLocalizations.of(context);
    final BuildContext toast = lastingToastContext(context) ?? context;
    final SettingsDraftController draft = ref.read(
      settingsDraftProvider.notifier,
    );
    final SaveOutcome outcome = await draft.save(section);
    if (!toast.mounted) return;
    switch (outcome) {
      case SaveDone(:final int saved, :final int notKept):
        showStashToast(
          toast,
          message: notKept > 0
              ? l.settingsNotKeptCount(notKept)
              : l.settingsSaved,
          actionLabel: saved > 0 ? l.settingsUndo : null,
          onAction: saved > 0
              ? () async {
                  final Result<void> r = await draft.undoLastSave();
                  if (!toast.mounted) return;
                  showStashToast(
                    toast,
                    message: r.failureOrNull == null
                        ? l.settingsUndone
                        : SettingsText.failure(l, r.failureOrNull!),
                  );
                }
              : null,
        );
      case SaveError(:final int saved) when saved > 0:
        showStashToast(toast, message: l.settingsSavedSomeFailed(saved));
      case SaveError() || SaveInvalid() || SaveNothing():
        break;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l = AppLocalizations.of(context);
    final SettingsDraft draft = ref.watch(settingsDraftProvider);
    final int dirty = draft.dirtyIn(section).length;
    final SaveStatus status = draft.statusOf(section);
    if (dirty == 0 && status is! SaveFailed) return const SizedBox.shrink();
    final bool saving = status is SaveInProgress;
    final ThemeData theme = Theme.of(context);
    return Material(
      key: const ValueKey<String>('settings-save-bar'),
      color: theme.colorScheme.surfaceContainerHigh,
      elevation: 3,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: StashTokens.space4,
            vertical: StashTokens.space2,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (status case SaveFailed(:final Failure failure))
                Padding(
                  padding: const EdgeInsets.only(bottom: StashTokens.space2),
                  child: Row(
                    key: const ValueKey<String>('settings-save-error'),
                    children: <Widget>[
                      Icon(
                        Icons.error_outline,
                        color: theme.colorScheme.error,
                        size: 18,
                      ),
                      const SizedBox(width: StashTokens.space2),
                      Expanded(
                        child: Text(
                          failure is OfflineFailure
                              ? l.settingsOfflineSaveBlocked
                              // APPU-7: the button below says Try again.
                              : '${SettingsText.failure(l, failure).replaceFirst(' ${l.settingsRetry}.', '')} ${l.settingsSaveFailedShort}',
                          style: TextStyle(color: theme.colorScheme.error),
                        ),
                      ),
                    ],
                  ),
                ),
              if (errorCount > 0 && draft.showErrorsFor.contains(section))
                Padding(
                  padding: const EdgeInsets.only(bottom: StashTokens.space2),
                  child: Text(
                    l.settingsInvalidCount(errorCount),
                    key: const ValueKey<String>('settings-invalid-summary'),
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                ),
              Wrap(
                alignment: WrapAlignment.end,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: StashTokens.space2,
                runSpacing: StashTokens.space2,
                children: <Widget>[
                  // D212: while saving, a spinner stands where the count
                  // line is; "Saving…" is its screen-reader label.
                  saving
                      ? StashSpinner(
                          key: const ValueKey<String>('settings-saving'),
                          semanticLabel: l.settingsSaving,
                        )
                      : Text(
                          l.settingsUnsavedCount(dirty),
                          key: const ValueKey<String>('settings-unsaved-count'),
                        ),
                  TextButton(
                    key: const ValueKey<String>('settings-discard'),
                    onPressed: saving
                        ? null
                        : () => ref
                              .read(settingsDraftProvider.notifier)
                              .discard(section),
                    child: Text(l.settingsDiscard),
                  ),
                  FilledButton(
                    key: const ValueKey<String>('settings-save'),
                    onPressed: saving || dirty == 0
                        ? null
                        : () => save(context, ref, section),
                    child: Text(
                      status is SaveFailed ? l.settingsRetry : l.settingsSave,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: StashTokens.space3),
    child: Row(
      children: <Widget>[
        Icon(icon, size: 18),
        const SizedBox(width: StashTokens.space2),
        Expanded(child: Text(text)),
      ],
    ),
  );
}

class _StateMessage extends StatelessWidget {
  const _StateMessage({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    this.action,
  });

  final IconData icon;
  final String title;
  final String body;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(StashTokens.space5),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                icon,
                size: StashTokens.iconState,
                color: StashPalette.of(context).textMuted,
              ),
              const SizedBox(height: StashTokens.space3),
              Text(title, style: text.titleMedium, textAlign: TextAlign.center),
              const SizedBox(height: StashTokens.space2),
              Text(body, style: text.bodyMedium, textAlign: TextAlign.center),
              if (action != null) ...<Widget>[
                const SizedBox(height: StashTokens.space4),
                action!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _LoadingSkeleton extends StatelessWidget {
  const _LoadingSkeleton({super.key});

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(StashTokens.space4),
    children: <Widget>[
      const LinearProgressIndicator(),
      for (int i = 0; i < 6; i++)
        Container(
          height: 48,
          margin: const EdgeInsets.only(top: StashTokens.space3),
          decoration: BoxDecoration(
            color: StashPalette.of(context).skeleton,
            borderRadius: BorderRadius.circular(StashTokens.radiusSm),
          ),
        ),
    ],
  );
}
