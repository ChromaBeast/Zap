import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:share_plus/share_plus.dart';
import 'package:unishare_app/features/auth/services/auth/auth_service.dart';
import 'package:unishare_app/shared/services/system/history/history_service.dart';
import 'package:unishare_app/features/friends/services/friends/friends_service.dart';
import 'package:unishare_app/shared/services/device/device_service.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer/telemetry/transfer_log_file_service.dart';
import 'package:unishare_app/shared/widgets/feedback/app_toast.dart';

class ProfileController extends GetxController {
  // â”€â”€ Services â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  final AuthService _auth = Get.find<AuthService>();
  final HistoryService _history = Get.find<HistoryService>();

  // â”€â”€ Reactive state â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  final totalFiles = 0.obs;
  final totalBytesSent = 0.obs;
  final totalBytesReceived = 0.obs;
  final isUpdatingName = false.obs;
  final appVersion = ''.obs;

  // â”€â”€ Computed â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  int get totalBytes => totalBytesSent.value + totalBytesReceived.value;

  int get friendCount {
    if (!Get.isRegistered<FriendsService>()) return 0;
    return Get.find<FriendsService>().friends.length;
  }

  int get deviceCount {
    if (!Get.isRegistered<DeviceService>()) return 0;
    return Get.find<DeviceService>().myDevices.length;
  }

  // â”€â”€ Lifecycle â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
  @override
  void onInit() {
    super.onInit();
    loadStats();
    _loadAppVersion();
  }

  Future<void> _loadAppVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      appVersion.value = info.version;
    } catch (e) {
      Get.log('ProfileController: failed to load app version: $e');
    }
  }

  Future<void> loadStats() async {
    final entries = await _history.getHistory();
    int sent = 0, received = 0;
    for (final e in entries) {
      if (e.isSender) {
        sent += e.fileSize;
      } else {
        received += e.fileSize;
      }
    }
    totalFiles.value = entries.length;
    totalBytesSent.value = sent;
    totalBytesReceived.value = received;
  }

  Future<void> updateDisplayName(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    isUpdatingName.value = true;
    try {
      await _auth.updateDisplayName(trimmed);
      update(); // rebuild ProfileScreen header
    } catch (e) {
      AppToast.error('Could not update name', detail: e.toString());
    } finally {
      isUpdatingName.value = false;
    }
  }

  Future<void> clearHistory() async {
    await _history.clearHistory();
    await loadStats();
  }

  Future<void> sendLogs() async {
    if (kIsWeb) {
      AppToast.info('Log sharing is not available on web');
      return;
    }
    if (!Get.isRegistered<TransferLogFileService>()) {
      AppToast.error('Log service unavailable');
      return;
    }

    try {
      final logFile = await Get.find<TransferLogFileService>().getLogFile();
      if (logFile == null || !await logFile.exists()) {
        AppToast.info('No log file available yet');
        return;
      }
      final stat = await logFile.stat();
      if (stat.size <= 0) {
        AppToast.info('Log file is empty');
        return;
      }

      await SharePlus.instance.share(
        ShareParams(
          text: 'UniShare transfer logs',
          files: <XFile>[XFile(logFile.path)],
          fileNameOverrides: const <String>['log.txt'],
        ),
      );
    } catch (e) {
      AppToast.error('Could not send logs', detail: e.toString());
    }
  }

  Future<void> clearLogs() async {
    if (kIsWeb) {
      AppToast.info('Log clearing is not available on web');
      return;
    }
    if (!Get.isRegistered<TransferLogFileService>()) {
      AppToast.error('Log service unavailable');
      return;
    }

    try {
      await Get.find<TransferLogFileService>().clearLogs();
      AppToast.success('Logs cleared');
    } catch (e) {
      AppToast.error('Could not clear logs', detail: e.toString());
    }
  }
}
