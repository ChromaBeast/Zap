import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:share_plus/share_plus.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/shared/services/system/history/history_service.dart';
import 'package:zap/shared/services/system/error/error_feedback.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/telemetry/transfer_log_file_service.dart';
import 'package:zap/shared/widgets/feedback/app_toast.dart';

class ProfileController extends GetxController {
  // Services.
  final AuthService _auth = Get.find<AuthService>();
  final HistoryService _history = Get.find<HistoryService>();

  // Reactive state.
  final totalFiles = 0.obs;
  final totalBytesSent = 0.obs;
  final totalBytesReceived = 0.obs;
  final isUpdatingName = false.obs;
  final appVersion = ''.obs;

  // Computed values.
  int get totalBytes => totalBytesSent.value + totalBytesReceived.value;

  int get friendCount {
    if (!Get.isRegistered<FriendsService>()) return 0;
    return Get.find<FriendsService>().friends.length;
  }

  int get deviceCount {
    if (!Get.isRegistered<DeviceService>()) return 0;
    return Get.find<DeviceService>().myDevices.length;
  }

  // Lifecycle.
  @override
  void onInit() {
    super.onInit();
    loadStats();
    unawaited(_loadAppVersion());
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
    var sent = 0;
    var received = 0;
    for (final entry in entries) {
      if (entry.isSender) {
        sent += entry.fileSize;
      } else {
        received += entry.fileSize;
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
      update();
    } catch (e) {
      ErrorFeedbackMapper.showToast(
        e,
        fallbackTitle: 'Could not update name',
        fallbackDetail: 'Please try again.',
      );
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
      final logService = Get.find<TransferLogFileService>();
      await logService.flush();
      final logFiles = await logService.getLogFiles();
      if (logFiles.isEmpty) {
        AppToast.info('No log file available yet');
        return;
      }

      final files = <XFile>[];
      final fileNameOverrides = <String>[];
      for (final file in logFiles) {
        if (!await file.exists()) continue;
        final stat = await file.stat();
        if (stat.size <= 0) continue;

        files.add(XFile(file.path));
        fileNameOverrides.add(
          file.path.endsWith('log.1.txt') ? 'log.1.txt' : 'log.txt',
        );
      }

      if (files.isEmpty) {
        AppToast.info('Log file is empty');
        return;
      }

      await SharePlus.instance.share(
        ShareParams(
          text: 'Zap transfer logs',
          files: files,
          fileNameOverrides: fileNameOverrides,
        ),
      );
    } catch (e) {
      ErrorFeedbackMapper.showToast(
        e,
        fallbackTitle: 'Could not send logs',
        fallbackDetail: 'Check storage access and retry.',
      );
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
      ErrorFeedbackMapper.showToast(
        e,
        fallbackTitle: 'Could not clear logs',
        fallbackDetail: 'Please try again.',
      );
    }
  }
}
