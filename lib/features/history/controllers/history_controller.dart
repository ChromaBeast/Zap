import 'dart:io' show File;

import 'package:file_picker/file_picker.dart';
import 'package:get/get.dart';
import 'package:path/path.dart' as p;
import 'package:unishare_app/core/models/shareable_file.dart';
import 'package:unishare_app/core/routes/app_routes.dart';
import 'package:unishare_app/core/services/device/device_service.dart';
import 'package:unishare_app/core/services/sharing/friends/friends_service.dart';
import 'package:unishare_app/core/services/system/history/history_file_actions_service.dart';
import 'package:unishare_app/core/services/system/history/history_service.dart';
import 'package:unishare_app/core/services/sharing/transfer/history/transfer_history_metadata_service.dart';
import 'package:unishare_app/core/database/database.dart';
import 'package:unishare_app/core/widgets/feedback/app_toast.dart';
import 'package:unishare_app/features/remote_share/controllers/remote_share_controller.dart';

class HistoryController extends GetxController {
  final HistoryService _historyService = Get.find<HistoryService>();
  final HistoryFileActionsService _fileActions = HistoryFileActionsService();
  final TransferHistoryMetadataService _metadataService =
      Get.find<TransferHistoryMetadataService>();

  // Use the generated class from Drift
  final history = <TransferHistoryTableData>[].obs;
  // Fix #13: search query reactive string
  final searchQuery = ''.obs;

  List<TransferHistoryTableData> get filteredHistory {
    final q = searchQuery.value.trim().toLowerCase();
    if (q.isEmpty) return history;
    return history
        .where((e) =>
            e.fileName.toLowerCase().contains(q) ||
            e.userOrDeviceName.toLowerCase().contains(q))
        .toList();
  }

  @override
  void onInit() {
    super.onInit();
    loadHistory();
  }

  Future<void> loadHistory() async {
    history.value = await _historyService.getHistory();
  }

  // Fix #8: await clearHistory and handle errors
  Future<void> clearHistory() async {
    try {
      await _historyService.clearHistory();
      _metadataService.clearAll();
      await loadHistory();
    } catch (e) {
      Get.log('HistoryController: clearHistory failed: $e');
      AppToast.error('Failed to clear history', detail: e.toString());
    }
  }

  void refreshHistory() {
    loadHistory();
  }

  Future<void> openEntry(TransferHistoryTableData item) async {
    if (!await _hasFile(item)) {
      AppToast.info('File is no longer available');
      return;
    }
    if (!await _fileActions.openPath(item.filePath!)) {
      AppToast.info('Open is not available on this platform');
    }
  }

  Future<void> revealEntry(TransferHistoryTableData item) async {
    if (!await _hasFile(item)) {
      AppToast.info('File is no longer available');
      return;
    }
    if (!await _fileActions.revealPath(item.filePath!)) {
      AppToast.info('Reveal is not available on this platform');
    }
  }

  Future<void> resendEntry(TransferHistoryTableData item) async {
    if (!await _hasFile(item)) {
      AppToast.info('File is no longer available');
      return;
    }

    try {
      final path = item.filePath!;
      final file = File(path);
      final remoteShare = Get.isRegistered<RemoteShareController>()
          ? Get.find<RemoteShareController>()
          : Get.put(RemoteShareController(), permanent: true);
      remoteShare.replaceSelectedPlatformFiles([
        PlatformFile(
          name: p.basename(path),
          size: await file.length(),
          path: path,
        ),
      ]);
      if (Get.currentRoute != AppRoutes.fileSelection) {
        Get.toNamed(AppRoutes.fileSelection);
      }
    } catch (e) {
      AppToast.error('Could not prepare resend', detail: e.toString());
    }
  }

  TransferHistoryMetadata? metadataFor(TransferHistoryTableData item) {
    return _metadataService.metadataForHistory(item.id);
  }

  List<TransferHistoryTableData> entriesForBatch(String? batchId) {
    if (batchId == null || batchId.isEmpty) return const [];
    final ids = _metadataService
        .metadataForBatch(batchId)
        .map((metadata) => metadata.historyId)
        .toSet();
    final items = history.where((item) => ids.contains(item.id)).toList();
    items.sort((left, right) => left.timestamp.compareTo(right.timestamp));
    return items;
  }

  Future<void> resendBatch(String? batchId) async {
    final items = entriesForBatch(batchId);
    if (items.isEmpty) {
      AppToast.info('Batch is no longer available');
      return;
    }
    final platformFiles = <PlatformFile>[];
    for (final item in items) {
      final path = item.filePath;
      if (path == null || path.isEmpty) continue;
      if (!await _fileActions.exists(path)) continue;
      final file = File(path);
      platformFiles.add(
        PlatformFile(
          name: p.basename(path),
          path: path,
          size: await file.length(),
        ),
      );
    }
    if (platformFiles.isEmpty) {
      AppToast.info('Files are no longer available');
      return;
    }

    final firstMetadata =
        _metadataService.metadataForBatch(batchId).firstOrNull;
    final remoteShare = Get.isRegistered<RemoteShareController>()
        ? Get.find<RemoteShareController>()
        : Get.put(RemoteShareController(), permanent: true);
    final shareableFiles = platformFiles
        .map(ShareableFile.fromPlatformFile)
        .toList(growable: false);

    if (firstMetadata?.targetKind == TransferTargetKind.device) {
      final device = Get.find<DeviceService>().myDevices.firstWhereOrNull(
            (candidate) => candidate.id == firstMetadata?.targetDeviceId,
          );
      if (device != null) {
        await remoteShare.sendFilesToDeviceBatch(shareableFiles, device);
        return;
      }
    }

    if (firstMetadata?.targetKind == TransferTargetKind.friend) {
      final friend = Get.find<FriendsService>().friends.firstWhereOrNull(
            (candidate) => candidate.friendUserId == firstMetadata?.targetUid,
          );
      if (friend != null) {
        await remoteShare.sendFilesToFriendBatch(shareableFiles, friend);
        return;
      }
    }

    await remoteShare.prepareFilesForPicker(platformFiles);
  }

  Future<void> removeEntry(
    TransferHistoryTableData item, {
    bool deleteFile = false,
  }) async {
    try {
      if (deleteFile && item.filePath?.isNotEmpty == true) {
        await _fileActions.deletePath(item.filePath!);
      }
      await _historyService.deleteEntry(item.id);
      _metadataService.removeHistory(item.id);
      await loadHistory();
      AppToast.success(
        deleteFile ? 'Deleted file and history' : 'Removed from history',
      );
    } catch (e) {
      AppToast.error('Could not remove item', detail: e.toString());
    }
  }

  Future<bool> _hasFile(TransferHistoryTableData item) {
    return _fileActions.exists(item.filePath);
  }
}
