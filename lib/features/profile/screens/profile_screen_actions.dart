import 'package:get/get.dart';
import 'package:unishare_app/app/routes/app_routes.dart';
import 'package:unishare_app/features/auth/services/auth/auth_service.dart';
import 'package:unishare_app/shared/services/system/shorebird/shorebird_service.dart';
import 'package:unishare_app/shared/services/system/shorebird/shorebird_update_result.dart';
import 'package:unishare_app/shared/widgets/dialogs/app_confirm_dialog.dart';
import 'package:unishare_app/shared/widgets/feedback/app_toast.dart';
import 'package:unishare_app/features/profile/controllers/profile_controller.dart';

Future<void> showRestartDialog(
  ShorebirdService shorebird,
  ShorebirdUpdateResult result,
) async {
  shorebird.dismissRestartPrompt();

  final restartNow = await Get.dialog<bool>(
    AppConfirmDialog(
      titleText: 'Restart to Update',
      contentText: result.detail ?? result.message,
      secondaryLabel: 'Later',
      onSecondary: () => Get.back(result: false),
      primaryLabel: 'Restart Now',
      onPrimary: () => Get.back(result: true),
    ),
    barrierDismissible: false,
  );

  if (restartNow == true) {
    await shorebird.restartApp();
  }
}

Future<void> handleUpdateTap(ShorebirdService shorebird) async {
  if (shorebird.isChecking.value || shorebird.isDownloading.value) {
    return;
  }

  if (shorebird.isReadyToRestart.value) {
    final patch = shorebird.nextPatchVersion.value;
    await showRestartDialog(
      shorebird,
      ShorebirdUpdateResult.restartRequired(
        nextPatchVersion: patch > 0 ? patch : null,
      ),
    );
    return;
  }

  final result = await shorebird.checkForUpdateAndInstall();
  switch (result.outcome) {
    case ShorebirdUpdateOutcome.unavailable:
    case ShorebirdUpdateOutcome.upToDate:
    case ShorebirdUpdateOutcome.updateAvailable:
      AppToast.info(result.message, detail: result.detail);
      return;
    case ShorebirdUpdateOutcome.updateInstalled:
    case ShorebirdUpdateOutcome.restartRequired:
      await showRestartDialog(shorebird, result);
      return;
    case ShorebirdUpdateOutcome.error:
      AppToast.error(result.message, detail: result.detail);
      return;
  }
}

String buildUpdateSubtitle(
  ShorebirdService shorebird,
  String version,
) {
  final patch = shorebird.currentPatchVersion.value;
  final nextPatch = shorebird.nextPatchVersion.value;
  final hasVersion = version.trim().isNotEmpty;

  if (shorebird.isChecking.value) {
    return 'Checking for updates...';
  }
  if (shorebird.isDownloading.value) {
    return 'Downloading patch... progress unavailable';
  }
  if (shorebird.isReadyToRestart.value) {
    if (nextPatch > 0) {
      return 'Patch $nextPatch ready. Restart required';
    }
    return 'Update ready. Restart required';
  }
  if (shorebird.isUpdateAvailable.value) {
    return 'Update available';
  }
  if (patch > 0) {
    return hasVersion ? 'Version $version Patch $patch' : 'Patch $patch';
  }
  return hasVersion ? 'Version $version' : 'No patches installed';
}

Future<void> confirmAndClearLogs(ProfileController controller) async {
  final confirmed = await Get.dialog<bool>(
    AppConfirmDialog(
      titleText: 'Clear Logs',
      contentText: 'This will erase the saved transfer log file. Continue?',
      secondaryLabel: 'Cancel',
      onSecondary: () => Get.back(result: false),
      primaryLabel: 'Clear',
      primaryFilled: false,
      primaryDestructive: true,
      onPrimary: () => Get.back(result: true),
    ),
  );

  if (confirmed == true) {
    await controller.clearLogs();
  }
}

Future<void> confirmLogout() async {
  final confirmed = await Get.dialog<bool>(
    AppConfirmDialog(
      titleText: 'Log Out',
      contentText: 'Are you sure you want to log out?',
      secondaryLabel: 'Cancel',
      onSecondary: () => Get.back(result: false),
      primaryLabel: 'Log Out',
      primaryFilled: false,
      primaryDestructive: true,
      onPrimary: () => Get.back(result: true),
    ),
  );

  if (confirmed == true) {
    await Get.find<AuthService>().signOut();
    Get.offAllNamed(AppRoutes.root);
  }
}
