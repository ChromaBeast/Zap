import 'dart:io';

import 'package:drift/drift.dart' as d;
import 'package:zap/shared/state/app_runtime.dart';
import 'package:path/path.dart' as p;
import 'package:zap/features/transfers/shared/services/notification/notification_service.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/shared/models/active_transfer.dart';
import 'package:zap/shared/services/system/history/history_service.dart';
import 'package:zap/shared/services/system/notification/notification_service.dart' as sys;
import 'package:zap/shared/utils/transfer_string_utils.dart';

class TransportTransferSupport {
  const TransportTransferSupport._();

  static NotificationService? _notificationService() {
    if (!Zap.isRegistered<NotificationService>()) {
      return null;
    }
    return Zap.find<NotificationService>();
  }

  static HistoryService? _historyService() {
    if (!Zap.isRegistered<HistoryService>()) {
      return null;
    }
    return Zap.find<HistoryService>();
  }

  static ActiveTransfer? findTransfer(
    List<ActiveTransfer> transfers,
    String transferId,
  ) {
    return transfers.firstWhereOrNull((item) => item.id == transferId);
  }

  static void upsertTransfer(
    AppSignalList<ActiveTransfer> transfers,
    ActiveTransfer transfer,
  ) {
    final index = transfers.indexWhere((item) => item.id == transfer.id);
    if (index >= 0) {
      transfers[index] = transfer;
    } else {
      transfers.add(transfer);
    }
  }

  static Future<void> writeHistory({
    required String transferId,
    required String fileName,
    required int fileSize,
    required String userOrDeviceName,
    required bool isSender,
    required String status,
    String? filePath,
  }) async {
    final history = _historyService();
    if (history == null) return;
    await history.addEntry(
      TransferHistoryTableCompanion.insert(
        id: transferId,
        fileName: fileName,
        fileSize: fileSize,
        userOrDeviceName: userOrDeviceName,
        isSender: isSender,
        timestamp: DateTime.now(),
        status: status,
        filePath: d.Value<String?>(filePath),
      ),
    );

    if (Zap.isRegistered<sys.SystemNoticeService>()) {
      final noticeService = Zap.find<sys.SystemNoticeService>();
      final isSuccess = status.toLowerCase() == 'completed' || status.toLowerCase() == 'accepted';
      final type = isSuccess ? 'transfer_completed' : 'transfer_failed';
      final title = isSuccess ? 'Transfer Completed' : 'Transfer Failed';
      final message = isSender
          ? (isSuccess ? 'Sent "$fileName" to $userOrDeviceName' : 'Failed to send "$fileName" to $userOrDeviceName')
          : (isSuccess ? 'Received "$fileName" from $userOrDeviceName' : 'Failed to receive "$fileName" from $userOrDeviceName');
      await noticeService.addNotice(
        title: title,
        message: message,
        type: type,
        metadata: transferId,
      );
    }
  }

  static Future<void> notifyStarted({
    required String transferId,
    required String fileName,
    required bool isDownload,
    required String status,
    required String detail,
  }) async {
    final notifications = _notificationService();
    if (notifications == null) return;
    await notifications.showTransferStartedNotification(
      transferId: transferId,
      fileName: fileName,
      isDownload: isDownload,
      status: status,
      detail: detail,
    );
  }

  static Future<void> notifyProgress({
    required String transferId,
    required String fileName,
    required bool isDownload,
    required double progress,
    required String detail,
  }) async {
    final notifications = _notificationService();
    if (notifications == null) return;
    await notifications.updateTransferProgressNotification(
      transferId: transferId,
      fileName: fileName,
      isDownload: isDownload,
      progress: progress,
      detail: detail,
    );
  }

  static Future<void> notifyCompleted({
    required String transferId,
    required String fileName,
    required bool isDownload,
    required String detail,
  }) async {
    final notifications = _notificationService();
    if (notifications == null) return;
    await notifications.completeTransferNotification(
      transferId: transferId,
      fileName: fileName,
      isDownload: isDownload,
      detail: detail,
    );
  }

  static Future<void> notifySkipped({
    required String transferId,
    required String fileName,
    required bool isDownload,
    required String detail,
  }) async {
    final notifications = _notificationService();
    if (notifications == null) return;
    await notifications.skipTransferNotification(
      transferId: transferId,
      fileName: fileName,
      isDownload: isDownload,
      detail: detail,
    );
  }

  static Future<void> notifyFailed({
    required String transferId,
    required String fileName,
    required bool isDownload,
    required String status,
    required String detail,
  }) async {
    final notifications = _notificationService();
    if (notifications == null) return;
    await notifications.failTransferNotification(
      transferId: transferId,
      fileName: fileName,
      isDownload: isDownload,
      status: status,
      detail: detail,
    );
  }

  static String buildSafeRelativePath({
    required String fileName,
    String? relativePath,
  }) {
    final parts = p.posix
        .split(relativePath ?? '')
        .map(TransferStringUtils.sanitizeFilename)
        .where((part) => part.isNotEmpty && part != '.' && part != '..')
        .toList(growable: false);
    if (parts.isEmpty) {
      return TransferStringUtils.sanitizeFilename(fileName);
    }
    return p.joinAll(parts);
  }

  static Future<String> resolveAvailablePath(String basePath) async {
    final ext = p.extension(basePath);
    final dir = p.dirname(basePath);
    final stem = p.basenameWithoutExtension(basePath);
    var suffix = 1;
    var candidate = basePath;
    while (await File(candidate).exists()) {
      candidate = p.join(dir, '$stem ($suffix)$ext');
      suffix += 1;
    }
    return candidate;
  }
}
