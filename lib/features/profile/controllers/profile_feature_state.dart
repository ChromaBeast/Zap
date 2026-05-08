import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:share_plus/share_plus.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/shared/services/system/history/history_service.dart';
import 'package:zap/shared/services/system/error/error_feedback.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/telemetry/transfer_log_file_service.dart';
import 'package:zap/shared/widgets/feedback/app_toast.dart';

class ProfileFeatureState extends AppFeatureState {
  // Services.
  final AuthService _auth = AppResources.find<AuthService>();
  final HistoryService _history = AppResources.find<HistoryService>();

  // Reactive state.
  final totalFiles = 0.signal;
  final totalBytesSent = 0.signal;
  final totalBytesReceived = 0.signal;
  final isUpdatingName = false.signal;
  final appVersion = ''.signal;

  // Computed values.
  int get totalBytes => totalBytesSent.value + totalBytesReceived.value;

  int get friendCount {
    if (!AppResources.isRegistered<FriendsService>()) return 0;
    return AppResources.find<FriendsService>().friends.length;
  }

  int get deviceCount {
    if (!AppResources.isRegistered<DeviceService>()) return 0;
    return AppResources.find<DeviceService>().myDevices.length;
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
      AppResources.log('ProfileFeatureState: failed to load app version: $e');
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
    if (!AppResources.isRegistered<TransferLogFileService>()) {
      AppToast.error('Log service unavailable');
      return;
    }

    try {
      final logService = AppResources.find<TransferLogFileService>();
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
          text: 'AppResources transfer logs',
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
    if (!AppResources.isRegistered<TransferLogFileService>()) {
      AppToast.error('Log service unavailable');
      return;
    }

    try {
      await AppResources.find<TransferLogFileService>().clearLogs();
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
