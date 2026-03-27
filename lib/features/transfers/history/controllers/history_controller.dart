import 'dart:io' show File;

import 'package:file_picker/file_picker.dart';
import 'package:get/get.dart';
import 'package:path/path.dart' as p;
import 'package:unishare_app/shared/models/shareable_file.dart';
import 'package:unishare_app/app/routes/app_routes.dart';
import 'package:unishare_app/shared/services/device/device_service.dart';
import 'package:unishare_app/features/friends/services/friends/friends_service.dart';
import 'package:unishare_app/shared/services/system/history/history_file_actions_service.dart';
import 'package:unishare_app/shared/services/system/history/history_service.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer/history/transfer_history_metadata_service.dart';
import 'package:unishare_app/shared/database/database.dart';
import 'package:unishare_app/shared/widgets/feedback/app_toast.dart';
import 'package:unishare_app/features/transfers/remote_share/controllers/remote_share_controller.dart';

part 'history_controller_resend.dart';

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
