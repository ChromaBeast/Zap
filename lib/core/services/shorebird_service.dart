import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:shorebird_code_push/shorebird_code_push.dart';

class ShorebirdService extends GetxService {
  static ShorebirdService get to => Get.find();

  final ShorebirdUpdater _updater = ShorebirdUpdater();

  final isChecking = false.obs;
  final isUpdateAvailable = false.obs;
  final isDownloading = false.obs;
  final isReadyToRestart = false.obs;
  final currentPatchVersion = 0.obs;

  @override
  void onInit() {
    super.onInit();
    _initShorebird();
  }

  Future<void> _initShorebird() async {
    try {
      if (!_updater.isAvailable) {
        Get.log('Shorebird updater is not available in this environment.');
        return;
      }
      final patch = await _updater.readCurrentPatch();
      currentPatchVersion.value = patch?.number ?? 0;
      await checkForUpdate();
    } catch (e) {
      Get.log('Shorebird init error: $e');
    }
  }

  Future<void> checkForUpdate() async {
    isChecking.value = true;
    try {
      final status = await _updater.checkForUpdate();
      
      if (status == UpdateStatus.outdated) {
        isUpdateAvailable.value = true;
        await _downloadUpdate();
      } else if (status == UpdateStatus.restartRequired) {
        isReadyToRestart.value = true;
      } else {
        isUpdateAvailable.value = false;
      }
    } catch (e) {
      Get.log('Shorebird check error: $e');
    } finally {
      isChecking.value = false;
    }
  }

  Future<void> _downloadUpdate() async {
    isDownloading.value = true;
    try {
      await _updater.update();
      isReadyToRestart.value = true;
    } catch (e) {
      Get.log('Shorebird download error: $e');
    } finally {
      isDownloading.value = false;
    }
  }

  void restartApp() {
    SystemNavigator.pop();
  }
}

