import 'package:zap/l10n/app_copy.dart';
import 'dart:io';
import 'dart:async';
import 'package:zap/shared/models/share_content_kind.dart';
import 'package:zap/shared/models/transfer_outcome.dart';
import 'package:zap/features/transfers/shared/services/transfer/history/transfer_history_metadata_service.dart';
import 'package:zap/shared/services/device/foreground_service_manager.dart';
import 'package:zap/shared/models/transfer_ui_phase.dart';

import 'package:drift/drift.dart' as d;
import 'package:zap/shared/state/zap.dart';
import 'package:path/path.dart' as p;
import 'package:zap/features/transfers/shared/services/notification/notification_service.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/shared/models/active_transfer.dart';
import 'package:zap/shared/services/system/history/history_service.dart';
import 'package:zap/shared/services/system/notification/notification_service.dart'
    as sys;
import 'package:zap/shared/utils/transfer_string_utils.dart';

class TransportTransferSupport {
  const TransportTransferSupport._();
  static void releaseTransfers(Iterable<ActiveTransfer> transfers) {
    for (final transfer in transfers) {
      unawaited(ForegroundServiceManager.stop(
          transferId: 'transport:${transfer.id}'));
    }
  }

  static void stageContent(String transferId, Object? kind) {
    _metadata()?.stageContentKind(
        transferId,
        kind is ShareContentKind ? kind : parseShareContentKind(kind));
  }

  static TransferHistoryMetadataService? _metadata() =>
      Zap.maybeFind<TransferHistoryMetadataService>();

  static NotificationService? _notificationService() =>
      Zap.isRegistered<NotificationService>()
          ? Zap.find<NotificationService>()
          : null;

  static HistoryService? _historyService() =>
      Zap.isRegistered<HistoryService>() ? Zap.find<HistoryService>() : null;

  static ActiveTransfer? findTransfer(
    List<ActiveTransfer> transfers,
    String transferId,
  ) =>
      transfers.firstWhereOrNull((item) => item.id == transferId);

  static void upsertTransfer(
      AppSignalList<ActiveTransfer> transfers, ActiveTransfer transfer,
      {void Function(String)? onInterrupted}) {
    if (!transfer.isDownload) {
      _metadata()?.markOwnSend(transfer.id);
    }
    final lease = 'transport:${transfer.id}';
    if (transfer.phase.isTerminal ||
        transfer.phase == TransferUiPhase.waiting) {
      unawaited(ForegroundServiceManager.stop(transferId: lease));
    } else {
      unawaited(ForegroundServiceManager.start(
          transferId: lease, onInterrupted: onInterrupted));
    }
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
    final metadata = _metadata();
    final historyId = isSender || metadata == null
        ? transferId
        : await metadata.historyIdForReceived(transferId);
    await history.addEntry(
      TransferHistoryTableCompanion.insert(
        id: historyId,
        fileName: fileName,
        fileSize: fileSize,
        userOrDeviceName: userOrDeviceName,
        isSender: isSender,
        timestamp: DateTime.now(),
        status: status,
        filePath: d.Value<String?>(filePath),
      ),
    );
    metadata?.attachToHistory(historyId,
        transferId: transferId,
        received: !isSender,
        // Without this an ordinary received file leaves no metadata, and the
        // next file under the same id would replace its history row.
        fallback: isSender
            ? null
            : TransferHistoryMetadata(
                historyId: historyId,
                transferId: transferId,
                routeType: TransferRouteType.nearby,
                encrypted: true,
                senderLabel: userOrDeviceName,
                receiverLabel: 'This device',
                targetKind: TransferTargetKind.nearby,
              ),
        savedPath: isSender ? null : filePath,
        sourcePath: isSender ? filePath : null,
        completedAt: isSender ? null : DateTime.now(),
        status: status);

    // Skipped (file already present) is a success: no failure notice.
    final isSuccess = parseTransferOutcome(status)?.isSuccess ?? false;
    if (!isSuccess && Zap.isRegistered<sys.SystemNoticeService>()) {
      final noticeService = Zap.find<sys.SystemNoticeService>();
      final message = isSender
          ? AppCopy.text('ui9cbdb4d',
              [(fileName).toString(), (userOrDeviceName).toString()])
          : AppCopy.text('ui77b9c131',
              [(fileName).toString(), (userOrDeviceName).toString()]);
      await noticeService.addNotice(
        title: AppCopy.text('ui8f6e8163'),
        message: message,
        type: 'transfer_failed',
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
    return TransferStringUtils.sanitizeRelativePath(
      relativePath,
      fileName: fileName,
    );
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

  /// Creates [file] empty, so that no other file saved at the same moment can
  /// take its name. False when a file with that name is already there.
  static Future<bool> claimFile(File file) async {
    await file.parent.create(recursive: true);
    try {
      await file.create(exclusive: true);
      return true;
    } on FileSystemException {
      if (await file.exists()) return false;
      rethrow;
    }
  }

  /// [resolveAvailablePath], with the path claimed; see [claimFile].
  static Future<String> claimAvailablePath(String basePath) async {
    while (true) {
      final candidate = await resolveAvailablePath(basePath);
      if (await claimFile(File(candidate))) return candidate;
    }
  }
}
