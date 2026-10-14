import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/ui.dart';
import '../data/update_service.dart' show UpdateFailure;
import '../state/app_update_controller.dart';

/// The About "Check for updates" row (D103). It stays one quiet row that
/// changes with the flow: Check, Checking…, Up to date, "Update available —
/// x.y.z" (tap to download and install), a progress bar with Cancel, the
/// install permission step, Installing…, or a plain-words error.
///
/// Only a tap on it contacts GitHub; nothing runs when the page opens.
class UpdateRow extends ConsumerStatefulWidget {
  const UpdateRow({super.key});

  @override
  ConsumerState<UpdateRow> createState() => _UpdateRowState();
}

class _UpdateRowState extends ConsumerState<UpdateRow>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Back from Android's "install unknown apps" page: carry on.
    if (state == AppLifecycleState.resumed) {
      ref.read(appUpdateProvider.notifier).onResumed();
    }
  }

  static String _mb(int bytes) => (bytes / (1024 * 1024)).toStringAsFixed(1);

  static String _error(AppLocalizations l, UpdateFailure f) => switch (f) {
    UpdateFailure.offline => l.updateErrOffline,
    UpdateFailure.service => l.updateErrService,
    UpdateFailure.noRelease => l.updateErrNoRelease,
    UpdateFailure.noAsset => l.updateErrNoAsset,
    UpdateFailure.download => l.updateErrDownload,
    UpdateFailure.signature => l.updateErrSignature,
    UpdateFailure.notNewer => l.updateErrNotNewer,
    UpdateFailure.install => l.updateErrInstall,
  };

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l = AppLocalizations.of(context);
    final StashPalette p = StashPalette.of(context);
    final UpdateState s = ref.watch(appUpdateProvider);
    final AppUpdateController c = ref.read(appUpdateProvider.notifier);
    const Key key = ValueKey<String>('admin-about-update');

    Widget row({
      required Widget leading,
      String? title,
      String? subtitle,
      Widget? trailing,
      VoidCallback? onTap,
      Widget? below,
    }) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          ListTile(
            key: key,
            leading: leading,
            title: title == null ? null : Text(title),
            subtitle: subtitle == null ? null : Text(subtitle),
            trailing: trailing,
            onTap: onTap,
          ),
          ?below,
        ],
      );
    }

    const Icon idle = Icon(Icons.system_update_outlined);
    return Semantics(
      liveRegion: true,
      child: switch (s) {
        UpdateIdle() => row(
          leading: idle,
          title: l.updateCheckTitle,
          subtitle: l.updateCheckDesc,
          onTap: c.check,
        ),
        // D212: the spinner alone; "Checking…" is its screen-reader label.
        UpdateChecking() => row(
          leading: SizedBox.square(
            dimension: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              semanticsLabel: l.updateChecking,
            ),
          ),
        ),
        UpdateCurrent(:final version) => row(
          leading: Icon(Icons.check_circle_outline, color: p.success),
          title: l.updateUpToDate,
          subtitle: l.updateUpToDateDesc('$version'),
          onTap: c.check,
        ),
        UpdateOffered(:final release, :final stalled) => row(
          leading: Icon(
            Icons.system_update,
            color: Theme.of(context).colorScheme.primary,
          ),
          title: l.updateAvailable('${release.version}'),
          subtitle: stalled ? l.updateInstallTimedOut : l.updateAvailableDesc,
          trailing: const Icon(Icons.download_outlined),
          onTap: c.startUpdate,
        ),
        UpdateDownloading(
          :final release,
          :final received,
          :final total,
          :final fraction,
        ) =>
          row(
            leading: const Icon(Icons.downloading_outlined),
            title: l.updateDownloading('${release.version}'),
            subtitle: total == null
                ? l.updateProgressMbOnly(_mb(received))
                : l.updateProgressMb(_mb(received), _mb(total)),
            trailing: IconButton(
              key: const ValueKey<String>('admin-about-update-cancel'),
              icon: const Icon(Icons.close),
              tooltip: l.updateCancel,
              onPressed: c.cancel,
            ),
            below: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: StashTokens.space4,
              ),
              child: LinearProgressIndicator(
                key: const ValueKey<String>('admin-about-update-progress'),
                value: fraction,
              ),
            ),
          ),
        UpdateNeedsPermission() => row(
          leading: const Icon(Icons.lock_open_outlined),
          title: l.updatePermissionTitle,
          subtitle: l.updatePermissionDesc,
          trailing: StashButton(
            key: const ValueKey<String>('admin-about-update-permission'),
            label: l.updatePermissionOpen,
            size: StashButtonSize.small,
            variant: StashButtonVariant.outline,
            onPressed: c.openPermissionSettings,
          ),
        ),
        UpdateInstalling() => row(
          leading: const SizedBox.square(
            dimension: 24,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          title: l.updateInstalling,
          subtitle: l.updateInstallingDesc,
        ),
        UpdateError(:final failure, :final release) => row(
          leading: Icon(Icons.error_outline, color: p.dangerInk),
          title: _error(l, failure),
          subtitle: l.updateTapRetry,
          onTap: release == null ? c.check : c.startUpdate,
        ),
      },
    );
  }
}
