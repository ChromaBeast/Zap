import 'package:flutter/services.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:shorebird_code_push/shorebird_code_push.dart';

import 'package:zap/shared/services/system/shorebird/app_restart.dart';
import 'package:zap/shared/services/system/shorebird/shorebird_update_result.dart';

class ShorebirdService extends AppResource {
  ShorebirdService({ShorebirdUpdater? updater}) : _updaterInstance = updater;
  static ShorebirdService get to => Zap.find();
  static const MethodChannel _restartChannel = MethodChannel('zap/restart');

  ShorebirdUpdater? _updaterInstance;
  ShorebirdUpdater get _updater => _updaterInstance ??= ShorebirdUpdater();

  final isChecking = false.signal;
  final isUpdateAvailable = false.signal;
  final isDownloading = false.signal;
  final isReadyToRestart = false.signal;
  final showRestartPrompt = false.signal;
  final currentPatchVersion = 0.signal;
  final nextPatchVersion = 0.signal;

  @override
  void onInit() {
    super.onInit();
    if (!AppPlatform.isWeb) _initShorebird();
  }

  Future<void> _initShorebird() async {
    try {
      if (AppPlatform.isWeb || !_updater.isAvailable) {
        Zap.log('Shorebird updater is not available in this environment.');
        return;
      }
      await _refreshPatchVersions();
      await refreshStatus(showLoadingState: false);
    } catch (e) {
      Zap.log('Shorebird init error: $e');
    }
  }

  Future<void> _refreshPatchVersions() async {
    final currentPatch = await _updater.readCurrentPatch();
    final nextPatch = await _updater.readNextPatch();
    currentPatchVersion.value = currentPatch?.number ?? 0;
    nextPatchVersion.value = nextPatch?.number ?? currentPatchVersion.value;
  }

  Future<ShorebirdUpdateResult> refreshStatus({
    bool showLoadingState = true,
  }) async {
    if (AppPlatform.isWeb || !_updater.isAvailable) {
      return ShorebirdUpdateResult.unavailable();
    }

    if (showLoadingState) {
      isChecking.value = true;
    }

    try {
      final status = await _updater.checkForUpdate();

      await _refreshPatchVersions();

      if (status == UpdateStatus.outdated) {
        isUpdateAvailable.value = true;
        isReadyToRestart.value = false;
        showRestartPrompt.value = false;
        return ShorebirdUpdateResult.updateAvailable();
      }

      if (status == UpdateStatus.restartRequired) {
        isUpdateAvailable.value = false;
        isReadyToRestart.value = true;
        showRestartPrompt.value = true;
        return ShorebirdUpdateResult.restartRequired(
          nextPatchVersion: nextPatchVersion.value,
        );
      }

      if (status == UpdateStatus.unavailable) {
        return ShorebirdUpdateResult.unavailable();
      }

      isUpdateAvailable.value = false;
      isReadyToRestart.value = false;
      showRestartPrompt.value = false;
      return ShorebirdUpdateResult.upToDate();
    } catch (e) {
      Zap.log('Shorebird check error: $e');
      return ShorebirdUpdateResult.error(
        'Could not check for updates.',
        detail: '$e',
      );
    } finally {
      if (showLoadingState) {
        isChecking.value = false;
      }
    }
  }

  Future<ShorebirdUpdateResult> checkForUpdateAndInstall() async {
    final status = await refreshStatus();
    if (status.outcome != ShorebirdUpdateOutcome.updateAvailable) {
      return status;
    }

    return downloadUpdate();
  }

  Future<ShorebirdUpdateResult> downloadUpdate() async {
    if (AppPlatform.isWeb || !_updater.isAvailable) {
      return ShorebirdUpdateResult.unavailable();
    }

    if (isDownloading.value) {
      return ShorebirdUpdateResult.updateAvailable();
    }

    isDownloading.value = true;
    try {
      await _updater.update();
      await _refreshPatchVersions();
      isUpdateAvailable.value = false;
      isReadyToRestart.value = true;
      showRestartPrompt.value = true;
      return ShorebirdUpdateResult.updateInstalled(
        nextPatchVersion: nextPatchVersion.value,
      );
    } on UpdateException catch (e) {
      Zap.log('Shorebird download error: $e');
      return ShorebirdUpdateResult.error(
        _messageForUpdateException(e),
        detail: e.message,
      );
    } catch (e) {
      Zap.log('Shorebird download error: $e');
      return ShorebirdUpdateResult.error(
        'The update could not be downloaded.',
        detail: '$e',
      );
    } finally {
      isDownloading.value = false;
    }
  }

  String _messageForUpdateException(UpdateException exception) {
    switch (exception.reason) {
      case UpdateFailureReason.noUpdate:
        return 'No new update is available.';
      case UpdateFailureReason.downloadFailed:
        return 'The update download failed.';
      case UpdateFailureReason.installFailed:
        return 'The downloaded patch could not be installed.';
      case UpdateFailureReason.unknown:
        return 'The update could not be completed.';
    }
  }

  void dismissRestartPrompt() {
    showRestartPrompt.value = false;
  }

  void promptForRestart() {
    if (isReadyToRestart.value) {
      showRestartPrompt.value = true;
    }
  }

  Future<void> restartApp() async {
    if (AppPlatform.isWeb) return;
    try {
      if (AppPlatform.isAndroid) {
        await _restartChannel.invokeMethod<void>('restartApp');
        return;
      }

      if (await relaunchCurrentApplication()) {
        return;
      }
    } catch (e) {
      Zap.log('Shorebird restart error: $e');
    }

    SystemNavigator.pop();
  }
}
