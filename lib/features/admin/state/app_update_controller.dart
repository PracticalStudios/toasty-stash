import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../../app/app_links.dart';
import '../data/update_installer.dart';
import '../data/update_service.dart';
import '../domain/app_update.dart';
import 'whats_new_tag.dart';

/// `owner/name` the updater asks; overridden in tests. While it is the
/// shipped placeholder the About row is hidden.
final Provider<String> updateRepoProvider = Provider<String>(
  (Ref ref) => releasesRepo,
);

/// Build-time switch for store builds: `--dart-define=UPDATER=off` hides the
/// row and stops every update request (F-Droid/Play flavors). Default on.
const bool updaterBuildEnabled = bool.fromEnvironment(
  'UPDATER',
  defaultValue: true,
);

/// Whether the updater is switched on (built in and a real repository set).
final Provider<bool> updatesEnabledProvider = Provider<bool>(
  (Ref ref) =>
      updaterBuildEnabled && !isPlaceholderLink(ref.watch(updateRepoProvider)),
);

final Provider<UpdateInstaller> updateInstallerProvider =
    Provider<UpdateInstaller>((Ref ref) => MethodChannelUpdateInstaller());

final Provider<UpdateService> updateServiceProvider = Provider<UpdateService>((
  Ref ref,
) {
  final UpdateInstaller installer = ref.watch(updateInstallerProvider);
  return UpdateService(
    repo: ref.watch(updateRepoProvider),
    abis: installer.abis,
    cacheDir: getTemporaryDirectory,
  );
});

/// Where the About "Check for updates" row is.
sealed class UpdateState {
  const UpdateState();
}

final class UpdateIdle extends UpdateState {
  const UpdateIdle();
}

final class UpdateChecking extends UpdateState {
  const UpdateChecking();
}

/// The installed version is the newest.
final class UpdateCurrent extends UpdateState {
  const UpdateCurrent(this.version);
  final AppVersion version;
}

/// A newer release is available (nothing downloaded yet, or the download
/// was cancelled / the confirm screen closed).
final class UpdateOffered extends UpdateState {
  const UpdateOffered(this.release, {this.stalled = false});
  final UpdateRelease release;

  /// Android never reported a status after the install was handed off.
  final bool stalled;
}

final class UpdateDownloading extends UpdateState {
  const UpdateDownloading(this.release, this.received, this.total);
  final UpdateRelease release;
  final int received;
  final int? total;

  /// 0..1, or null when the size is unknown.
  double? get fraction =>
      total == null || total! <= 0 ? null : (received / total!).clamp(0.0, 1.0);
}

/// Downloaded; Android's "install unknown apps" permission is missing.
final class UpdateNeedsPermission extends UpdateState {
  const UpdateNeedsPermission(this.release);
  final UpdateRelease release;
}

/// Handed to Android's installer; waiting for it.
final class UpdateInstalling extends UpdateState {
  const UpdateInstalling(this.release);
  final UpdateRelease release;
}

/// A step failed. [release] is set once one was found (tap retries the
/// download); null after a failed check (tap checks again).
final class UpdateError extends UpdateState {
  const UpdateError(this.failure, [this.release]);
  final UpdateFailure failure;
  final UpdateRelease? release;
}

/// Runs the update flow. Nothing happens until [check] (the user's tap):
/// no start-up or background check (D103 Q2 C).
class AppUpdateController extends Notifier<UpdateState> {
  /// Android gets this long to report an install status before the row goes
  /// back to "available" (the session may still be on screen; a check or a
  /// retry is then the way out).
  static const Duration installTimeout = Duration(minutes: 2);

  UpdateCancelToken? _cancel;
  StreamSubscription<InstallStatus>? _events;
  Timer? _installTimer;

  UpdateService get _service => ref.read(updateServiceProvider);
  UpdateInstaller get _installer => ref.read(updateInstallerProvider);

  @override
  UpdateState build() {
    if (ref.watch(updatesEnabledProvider)) {
      _events = _installer.events.listen(_onInstallStatus);
      ref.onDispose(() {
        _events?.cancel();
        _installTimer?.cancel();
      });
      // What was installed no longer needs its downloaded APK.
      final AppVersion? v = AppVersion.tryParse(
        ref.read(installedVersionProvider),
      );
      if (v != null) unawaited(_service.clearInstalled(v));
    }
    return const UpdateIdle();
  }

  bool get _busy =>
      state is UpdateChecking ||
      state is UpdateDownloading ||
      state is UpdateInstalling;

  /// One request to GitHub.
  Future<void> check() async {
    if (_busy || !ref.read(updatesEnabledProvider)) return;
    final AppVersion? installed = AppVersion.tryParse(
      ref.read(installedVersionProvider),
    );
    if (installed == null) {
      state = const UpdateError(UpdateFailure.service);
      return;
    }
    state = const UpdateChecking();
    try {
      final UpdateCheckResult r = await _service.check(installed);
      if (!ref.mounted) return;
      state = switch (r) {
        UpdateUpToDate(:final AppVersion installed) => UpdateCurrent(installed),
        UpdateAvailable(:final UpdateRelease release) => UpdateOffered(release),
      };
    } on UpdateException catch (e) {
      if (ref.mounted) state = UpdateError(e.failure);
    }
  }

  /// Download the offered release, then hand it to Android.
  Future<void> startUpdate() async {
    final UpdateState s = state;
    final UpdateRelease? release = switch (s) {
      UpdateOffered(:final UpdateRelease release) => release,
      UpdateNeedsPermission(:final UpdateRelease release) => release,
      UpdateError(:final UpdateRelease? release) => release,
      _ => null,
    };
    if (release == null || _busy) return;
    final UpdateCancelToken token = _cancel = UpdateCancelToken();
    state = UpdateDownloading(release, 0, release.asset.size);
    final Stopwatch tick = Stopwatch()..start();
    try {
      final File? file = await _service.download(
        release,
        cancel: token,
        onProgress: (int received, int? total) {
          if (!ref.mounted || token.isCancelled) return;
          if (tick.elapsedMilliseconds < 150 && received != total) return;
          tick.reset();
          state = UpdateDownloading(release, received, total);
        },
      );
      if (!ref.mounted) return;
      if (file == null) {
        state = UpdateOffered(release); // cancelled; partial file deleted
        return;
      }
      await _install(release, file);
    } on UpdateException catch (e) {
      if (ref.mounted) state = UpdateError(e.failure, release);
    }
  }

  Future<void> _install(UpdateRelease release, File file) async {
    if (!await _installer.canInstall()) {
      if (ref.mounted) state = UpdateNeedsPermission(release);
      return;
    }
    if (!ref.mounted) return;
    _installTimer?.cancel();
    state = UpdateInstalling(release);
    _installTimer = Timer(installTimeout, () {
      if (ref.mounted && state is UpdateInstalling) {
        state = UpdateOffered(release, stalled: true);
      }
    });
    await ref.read(whatsNewTagProvider.notifier).recordBeforeUpdate();
    try {
      await _installer.install(file.path);
    } on InstallNotPermitted {
      if (ref.mounted) state = UpdateNeedsPermission(release);
    } on UpdateException catch (e) {
      await _service.clear();
      if (ref.mounted) state = UpdateError(e.failure, release);
    }
  }

  void _onInstallStatus(InstallStatus status) {
    final UpdateState s = state;
    if (s is! UpdateInstalling) return;
    _installTimer?.cancel();
    _installTimer = null;
    switch (status) {
      case InstallStatus.pendingUserAction:
        break; // Android's own screen is up.
      case InstallStatus.success:
        unawaited(_service.clear());
        state = UpdateCurrent(s.release.version);
      case InstallStatus.aborted:
        state = UpdateOffered(s.release); // the file is kept for a retry
      case InstallStatus.failure:
        unawaited(_service.clear());
        state = UpdateError(UpdateFailure.install, s.release);
    }
  }

  /// Stops the download; the partial file is kept so a retry resumes.
  void cancel() => _cancel?.cancel();

  /// Opens Android's "Install unknown apps" page for this app.
  Future<void> openPermissionSettings() => _installer.openInstallSettings();

  /// The app came back to the front: carry on when the permission was given.
  Future<void> onResumed() async {
    if (state is UpdateNeedsPermission && await _installer.canInstall()) {
      await startUpdate();
    }
  }
}

final NotifierProvider<AppUpdateController, UpdateState> appUpdateProvider =
    NotifierProvider<AppUpdateController, UpdateState>(AppUpdateController.new);
