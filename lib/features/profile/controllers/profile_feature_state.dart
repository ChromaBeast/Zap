import 'package:zap/l10n/app_copy.dart';
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:share_plus/share_plus.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/shared/services/system/history/history_service.dart';
import 'package:zap/shared/services/system/error/error_feedback.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/features/transfers/history/models/history_category_match.dart';
import 'package:zap/features/transfers/history/models/history_filter_models.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/telemetry/transfer_log_file_service.dart';
import 'package:zap/core/widgets/app_toast.dart';

class ProfileFeatureState extends AppFeatureState {
  // Services.
  final AuthService _auth = Zap.find<AuthService>();
  final HistoryService _history = Zap.find<HistoryService>();

  // Reactive state.
  final totalFiles = 0.signal;
  final totalBytesSent = 0.signal;
  final totalBytesReceived = 0.signal;
  final videoBytes = 0.signal;
  final imageBytes = 0.signal;
  final documentBytes = 0.signal;
  final isUpdatingName = false.signal;
  final appVersion = ''.signal;

  // Computed values.
  int get totalBytes => totalBytesSent.value + totalBytesReceived.value;

  int get friendCount {
    if (!Zap.isRegistered<FriendsService>()) return 0;
    return Zap.find<FriendsService>().friends.length;
  }

  int get deviceCount {
    if (!Zap.isRegistered<DeviceService>()) return 0;
    return Zap.find<DeviceService>()
        .myDevices
        .where((device) => device.isInstalledAppDevice)
        .length;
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
      Zap.log('ProfileFeatureState: failed to load app version: $e');
    }
  }

  Future<void> loadStats() async {
    final entries = await _history.getHistory();
    var sent = 0;
    var received = 0;
    var videos = 0;
    var images = 0;
    var documents = 0;
    for (final entry in entries) {
      if (historyCategoryMatches(entry.fileName, HistoryCategory.videos)) {
        videos += entry.fileSize;
      } else if (historyCategoryMatches(
          entry.fileName, HistoryCategory.images)) {
        images += entry.fileSize;
      } else if (historyCategoryMatches(
          entry.fileName, HistoryCategory.documents)) {
        documents += entry.fileSize;
      }
      if (entry.isSender) {
        sent += entry.fileSize;
      } else {
        received += entry.fileSize;
      }
    }
    totalFiles.value = entries.length;
    totalBytesSent.value = sent;
    totalBytesReceived.value = received;
    videoBytes.value = videos;
    imageBytes.value = images;
    documentBytes.value = documents;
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
        fallbackTitle: AppCopy.text('uia57007d7'),
        fallbackDetail: AppCopy.text('ui743c7de0'),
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
      AppToast.info(AppCopy.text('uid8afe88c'));
      return;
    }
    if (!Zap.isRegistered<TransferLogFileService>()) {
      AppToast.error(AppCopy.text('ui6241dfc'));
      return;
    }

    try {
      final logService = Zap.find<TransferLogFileService>();
      await logService.flush();
      final logFiles = await logService.getLogFiles();
      if (logFiles.isEmpty) {
        AppToast.info(AppCopy.text('uic595853'));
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
        AppToast.info(AppCopy.text('uid7ecab2a'));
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
        fallbackTitle: AppCopy.text('uia636709e'),
        fallbackDetail: AppCopy.text('uiddf4f36b'),
      );
    }
  }

  Future<void> clearLogs() async {
    if (kIsWeb) {
      AppToast.info(AppCopy.text('ui47971dfd'));
      return;
    }
    if (!Zap.isRegistered<TransferLogFileService>()) {
      AppToast.error(AppCopy.text('ui6241dfc'));
      return;
    }

    try {
      await Zap.find<TransferLogFileService>().clearLogs();
      AppToast.success(AppCopy.text('uid012157a'));
    } catch (e) {
      ErrorFeedbackMapper.showToast(
        e,
        fallbackTitle: AppCopy.text('ui68939bad'),
        fallbackDetail: AppCopy.text('ui743c7de0'),
      );
    }
  }
}
