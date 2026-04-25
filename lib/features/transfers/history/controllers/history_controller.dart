import 'dart:async';
import 'dart:io' show File;

import 'package:file_picker/file_picker.dart';
import 'package:get/get.dart';
import 'package:path/path.dart' as p;
import 'package:zap/shared/models/shareable_file.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/shared/services/system/history/history_file_actions_service.dart';
import 'package:zap/shared/services/system/history/history_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/history/transfer_history_metadata_service.dart';
import 'package:zap/features/transfers/history/models/history_activity_preview_entry.dart';
import 'package:zap/features/transfers/history/models/history_filter_models.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/shared/services/system/error/error_feedback.dart';
import 'package:zap/shared/widgets/feedback/app_toast.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_controller.dart';

part 'history_controller_resend.dart';

class HistoryController extends GetxController {
  static const int _historyLimit = 50;
  static const int _recentHistoryLimit = 100;

  final HistoryService _historyService = Get.find<HistoryService>();
  final HistoryFileActionsService _fileActions = HistoryFileActionsService();
  final TransferHistoryMetadataService _metadataService =
      Get.find<TransferHistoryMetadataService>();
  StreamSubscription<List<TransferHistoryTableData>>? _historySubscription;
  StreamSubscription<List<TransferHistoryTableData>>?
      _recentHistorySubscription;

  // Use the generated class from Drift
  final history = <TransferHistoryTableData>[].obs;
  final recentTerminalHistory = <TransferHistoryTableData>[].obs;
  // Fix #13: search query reactive string
  final searchQuery = ''.obs;
  final filterState = const HistoryFilterState().obs;
  final bulkState = const HistoryBulkSelectionState().obs;

  List<TransferHistoryTableData> get filteredHistory {
    final q = searchQuery.value.trim().toLowerCase();
    final filters = filterState.value;
    return history.where((entry) {
      if (q.isNotEmpty &&
          !entry.fileName.toLowerCase().contains(q) &&
          !entry.userOrDeviceName.toLowerCase().contains(q)) {
        return false;
      }
      if (filters.direction == HistoryDirectionFilter.sent && !entry.isSender) {
        return false;
      }
      if (filters.direction == HistoryDirectionFilter.received &&
          entry.isSender) {
        return false;
      }
      final status = entry.status.toLowerCase();
      if (filters.status == HistoryStatusFilter.success &&
          status != 'completed' &&
          status != 'accepted') {
        return false;
      }
      if (filters.status == HistoryStatusFilter.failed &&
          status != 'failed' &&
          status != 'cancelled' &&
          status != 'timedout' &&
          status != 'timeout') {
        return false;
      }
      if (filters.status == HistoryStatusFilter.pending &&
          status != 'pending' &&
          status != 'inprogress' &&
          status != 'transferring') {
        return false;
      }
      if (filters.from != null && entry.timestamp.isBefore(filters.from!)) {
        return false;
      }
      if (filters.to != null && entry.timestamp.isAfter(filters.to!)) {
        return false;
      }
      if (filters.route.trim().isNotEmpty) {
        final metadata = metadataFor(entry);
        final routeLabel = metadata?.routeLabel.toLowerCase() ?? '';
        if (!routeLabel.contains(filters.route.trim().toLowerCase())) {
          return false;
        }
      }
      return true;
    }).toList(growable: false);
  }

  HistoryAnalyticsSnapshot get analytics =>
      HistoryAnalyticsSnapshot.fromEntries(filteredHistory);

  @override
  void onInit() {
    super.onInit();
    _bindHistoryStreams();
    unawaited(loadHistory());
    unawaited(loadRecentTerminalHistory());
  }

  Future<void> loadHistory() async {
    history.value = await _historyService.getHistory(limit: _historyLimit);
  }

  Future<void> loadRecentTerminalHistory() async {
    recentTerminalHistory.value =
        await _historyService.getHistory(limit: _recentHistoryLimit);
  }

  // Fix #8: await clearHistory and handle errors
  Future<void> clearHistory() async {
    try {
      await _historyService.clearHistory();
      _metadataService.clearAll();
      history.clear();
      recentTerminalHistory.clear();
    } catch (e) {
      Get.log('HistoryController: clearHistory failed: $e');
      ErrorFeedbackMapper.showToast(
        e,
        fallbackTitle: 'Failed to clear history',
        fallbackDetail: 'Please try again.',
      );
    }
  }

  void updateFilters(HistoryFilterState next) {
    filterState.value = next;
  }

  void clearFilters() {
    filterState.value = const HistoryFilterState();
  }

  void toggleBulkSelectionMode([bool? enabled]) {
    final nextEnabled = enabled ?? !bulkState.value.enabled;
    bulkState.value = HistoryBulkSelectionState(enabled: nextEnabled, ids: {});
  }

  void toggleBulkEntry(String id) {
    final ids = bulkState.value.ids.toSet();
    if (ids.contains(id)) {
      ids.remove(id);
    } else {
      ids.add(id);
    }
    bulkState.value = bulkState.value.copyWith(ids: ids);
  }

  Future<void> removeSelectedEntries({bool deleteFile = false}) async {
    final selectedIds = bulkState.value.ids.toList(growable: false);
    if (selectedIds.isEmpty) return;

    for (final id in selectedIds) {
      final entry = history.firstWhereOrNull((item) => item.id == id);
      if (entry != null) {
        await removeEntry(entry, deleteFile: deleteFile);
      }
    }
    toggleBulkSelectionMode(false);
  }

  Future<void> resendSelectedEntries() async {
    final selectedIds = bulkState.value.ids.toList(growable: false);
    if (selectedIds.isEmpty) return;

    final selectedEntries = history
        .where((entry) => selectedIds.contains(entry.id))
        .toList(growable: false);
    if (selectedEntries.isEmpty) return;

    final platformFiles = <PlatformFile>[];
    for (final entry in selectedEntries) {
      final path = entry.filePath;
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
      AppToast.info('Selected files are no longer available');
      return;
    }

    await _remoteShareController().prepareFilesForPicker(platformFiles);
    toggleBulkSelectionMode(false);
    if (Get.currentRoute != AppRoutes.fileSelection) {
      Get.toNamed(AppRoutes.fileSelection);
    }
    AppToast.success('Prepared ${platformFiles.length} files for resend');
  }

  void refreshHistory() {
    unawaited(loadHistory());
  }

  List<HistoryActivityPreviewEntry> recentActivityEntries({int limit = 5}) {
    if (limit <= 0) return const [];

    final source = recentTerminalHistory;
    if (source.isEmpty) return const [];

    final consumedIds = <String>{};
    final entries = <HistoryActivityPreviewEntry>[];

    for (final item in source) {
      if (consumedIds.contains(item.id)) continue;

      final metadata = metadataFor(item);
      final batchId = metadata?.batchId;
      final batchItems = batchId == null
          ? <TransferHistoryTableData>[item]
          : entriesForBatch(batchId, source: recentTerminalHistory);

      if (batchId != null && batchItems.length > 1) {
        entries.add(
          HistoryActivityPreviewEntry(
            items: batchItems,
            metadata: metadata,
          ),
        );
        consumedIds.addAll(batchItems.map((entry) => entry.id));
      } else {
        entries.add(
          HistoryActivityPreviewEntry(
            items: [item],
            metadata: metadata,
          ),
        );
        consumedIds.add(item.id);
      }

      if (entries.length >= limit) break;
    }

    return entries;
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

  List<TransferHistoryTableData> entriesForBatch(
    String? batchId, {
    Iterable<TransferHistoryTableData>? source,
  }) {
    if (batchId == null || batchId.isEmpty) return const [];
    final ids = _metadataService
        .metadataForBatch(batchId)
        .map((metadata) => metadata.historyId)
        .toSet();
    final items =
        (source ?? history).where((item) => ids.contains(item.id)).toList();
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
      ErrorFeedbackMapper.showToast(
        e,
        fallbackTitle: 'Could not remove item',
        fallbackDetail: 'Please try again.',
      );
    }
  }

  Future<bool> _hasFile(TransferHistoryTableData item) {
    return _fileActions.exists(item.filePath);
  }

  void _bindHistoryStreams() {
    _historySubscription?.cancel();
    _recentHistorySubscription?.cancel();

    _historySubscription =
        _historyService.watchHistory(limit: _historyLimit).listen(
      (entries) {
        history.assignAll(entries);
      },
      onError: (Object error, StackTrace stackTrace) {
        Get.log('HistoryController: history stream failed: $error');
      },
    );

    _recentHistorySubscription =
        _historyService.watchTerminalHistory(limit: _recentHistoryLimit).listen(
      (entries) {
        recentTerminalHistory.assignAll(entries);
      },
      onError: (Object error, StackTrace stackTrace) {
        Get.log('HistoryController: recent history stream failed: $error');
      },
    );
  }

  @override
  void onClose() {
    _historySubscription?.cancel();
    _recentHistorySubscription?.cancel();
    super.onClose();
  }
}
