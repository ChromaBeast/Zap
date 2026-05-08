import 'package:zap/shared/state/app_runtime.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:zap/shared/services/system/app_update/app_update_models.dart';
import 'package:zap/shared/services/system/shorebird/shorebird_service.dart';

class PlatformAppUpdateActionExecutor implements AppUpdateActionExecutor {
  PlatformAppUpdateActionExecutor({
    required ShorebirdService shorebirdService,
  }) : _shorebirdService = shorebirdService;

  final ShorebirdService _shorebirdService;

  @override
  Future<void> execute(AppUpdateActionIntent intent) async {
    switch (intent.kind) {
      case AppUpdateActionKind.none:
        return;
      case AppUpdateActionKind.downloadShorebirdPatch:
        await _shorebirdService.checkForUpdateAndInstall();
        return;
      case AppUpdateActionKind.restartApp:
        await _shorebirdService.restartApp();
        return;
      case AppUpdateActionKind.androidImmediateUpdate:
        await _runAndroidImmediateUpdate(intent);
        return;
      case AppUpdateActionKind.openStore:
        await _launchStoreUri(intent.uri);
        return;
    }
  }

  Future<void> _runAndroidImmediateUpdate(AppUpdateActionIntent intent) async {
    if (!AppPlatform.isAndroid) {
      await _launchStoreUri(intent.uri);
      return;
    }

    try {
      final info = await InAppUpdate.checkForUpdate();
      final canRunImmediate =
          info.updateAvailability == UpdateAvailability.updateAvailable &&
              info.immediateUpdateAllowed;
      final isDeveloperTriggered =
          info.updateAvailability ==
              UpdateAvailability.developerTriggeredUpdateInProgress;

      if (canRunImmediate || isDeveloperTriggered) {
        final result = await InAppUpdate.performImmediateUpdate();
        if (result == AppUpdateResult.success) {
          return;
        }
      }
    } catch (e) {
      AppResources.log('AppUpdate: Android immediate update failed: $e');
    }

    await _launchStoreUri(intent.uri);
  }

  Future<void> _launchStoreUri(Uri? uri) async {
    if (uri == null) {
      throw StateError('No store URL configured for this platform.');
    }

    final launched = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );
    if (!launched) {
      throw StateError('Could not open the store page.');
    }
  }
}
