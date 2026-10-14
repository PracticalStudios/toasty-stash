import 'dart:async';

import 'package:flutter/services.dart';

import 'update_service.dart';

/// Channel of the Android side (`AppUpdater.kt`).
const String updatesChannelName = 'toasty.stash/updates';

/// What Android reports while it installs the update.
enum InstallStatus {
  /// Android is showing its own confirm screen (the first update, or when
  /// the app is not yet the installer of record).
  pendingUserAction,

  /// Installed (the app is normally killed first, so rarely seen).
  success,

  /// The user closed Android's confirm screen.
  aborted,

  /// Android refused or failed.
  failure,
}

/// The install step is missing the "install unknown apps" permission.
class InstallNotPermitted implements Exception {
  const InstallNotPermitted();
}

/// Bridge to Android's PackageInstaller. Faked in tests.
abstract class UpdateInstaller {
  /// `Build.SUPPORTED_ABIS`, most preferred first; empty when unknown.
  Future<List<String>> abis();

  /// Whether this app may install packages
  /// (`PackageManager.canRequestPackageInstalls`).
  Future<bool> canInstall();

  /// Opens Android's "Install unknown apps" page for this app.
  Future<void> openInstallSettings();

  /// Checks the APK's signer and version, then commits a PackageInstaller
  /// session. Completes once the session is committed. Throws
  /// [InstallNotPermitted] or an [UpdateException] (signature, notNewer,
  /// install).
  Future<void> install(String path);

  /// Progress of the committed session.
  Stream<InstallStatus> get events;
}

class MethodChannelUpdateInstaller implements UpdateInstaller {
  MethodChannelUpdateInstaller({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel(updatesChannelName) {
    _channel.setMethodCallHandler((MethodCall call) async {
      if (call.method != 'installStatus') return;
      final Object? s = (call.arguments as Map<Object?, Object?>?)?['status'];
      _events.add(switch (s) {
        'pending_user_action' => InstallStatus.pendingUserAction,
        'success' => InstallStatus.success,
        'aborted' => InstallStatus.aborted,
        _ => InstallStatus.failure,
      });
    });
  }

  final MethodChannel _channel;
  final StreamController<InstallStatus> _events =
      StreamController<InstallStatus>.broadcast();

  @override
  Stream<InstallStatus> get events => _events.stream;

  @override
  Future<List<String>> abis() async {
    try {
      final List<Object?>? l = await _channel.invokeListMethod<Object?>('abis');
      return <String>[...?l?.whereType<String>()];
    } on MissingPluginException {
      return const <String>[];
    } on PlatformException {
      return const <String>[];
    }
  }

  @override
  Future<bool> canInstall() async {
    try {
      return await _channel.invokeMethod<bool>('canInstall') ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<void> openInstallSettings() async {
    try {
      await _channel.invokeMethod<void>('openInstallSettings');
    } on MissingPluginException {
      // Not on Android.
    } on PlatformException {
      // No settings page to open.
    }
  }

  @override
  Future<void> install(String path) async {
    try {
      await _channel.invokeMethod<void>('install', <String, Object?>{
        'path': path,
      });
    } on PlatformException catch (e) {
      throw switch (e.code) {
        'not_permitted' => const InstallNotPermitted(),
        'signature_mismatch' => UpdateException(
          UpdateFailure.signature,
          e.message,
        ),
        'not_newer' => UpdateException(UpdateFailure.notNewer, e.message),
        _ => UpdateException(UpdateFailure.install, e.message),
      };
    } on MissingPluginException {
      throw const UpdateException(UpdateFailure.install, 'no installer');
    }
  }
}
