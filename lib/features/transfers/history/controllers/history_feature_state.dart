import 'package:zap/l10n/app_copy.dart';
import 'dart:async';
import 'package:zap/features/transfers/shared/services/share/share_content_service.dart';
import 'package:zap/shared/services/device/foreground_service_manager.dart';
import 'package:zap/features/transfers/shared/services/transfer/recovery/transfer_recovery_service.dart';
import 'package:flutter/material.dart';
import 'dart:io' show File;

import 'package:zap/shared/state/zap.dart';
import 'package:path/path.dart' as p;
import 'package:zap/shared/models/shareable_file.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/models/device_model.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/features/friends/models/friend_model.dart';
import 'package:zap/shared/services/system/history/history_file_actions_service.dart';
import 'package:zap/features/transfers/shared/widgets/share_content_preview.dart';
import 'package:zap/shared/services/system/history/history_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/history/transfer_history_metadata_service.dart';
import 'package:zap/features/transfers/history/models/history_activity_preview_entry.dart';
import 'package:zap/features/transfers/history/models/history_filter_models.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/shared/services/system/error/error_feedback.dart';
import 'package:zap/core/widgets/app_toast.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';

part 'history_feature_state_resend.dart';
part 'history_feature_state_activity.dart';
part 'history_feature_state_bulk.dart';
part 'history_feature_state_autoresume.dart';

class HistoryFeatureState extends AppFeatureState {
  static const int _historyLimit = 50;
  static const int _recentHistoryLimit = 100;

  final HistoryService _historyService = Zap.find<HistoryService>();
  final HistoryFileActionsService _fileActions = HistoryFileActionsService();
  final TransferHistoryMetadataService _metadataService =
      Zap.find<TransferHistoryMetadataService>();
  StreamSubscription<List<TransferHistoryTableData>>? _historySubscription;
  StreamSubscription<List<TransferHistoryTableData>>?
      _recentHistorySubscription;
  final autoResumeIds = <String>{}.signal;
  StreamSubscription? _devicesResumeSub;
  StreamSubscription? _friendsResumeSub;

  // Use the generated class from Drift
  final history = <TransferHistoryTableData>[].signal;
  final recentTerminalHistory = <TransferHistoryTableData>[].signal;
  // Fix #13: search query reactive string
  final searchQuery = ''.signal;
  final filterState = const HistoryFilterState().signal;
  final bulkState = const HistoryBulkSelectionState().signal;

  // The getter is read several times per build and per tap; reuse the last
  // result while its inputs are unchanged. The route filter also depends on
  // metadata that is not tracked here, so it is never cached.
  List<TransferHistoryTableData>? _filteredCache;
  List<TransferHistoryTableData>? _filteredSource;
  String? _filteredQuery;
  HistoryFilterState? _filteredFilters;

  List<TransferHistoryTableData> get filteredHistory {
    final q = searchQuery.value.trim().toLowerCase();
    final filters = filterState.value;
    final source = history.value;
    final cache = _filteredCache;
    if (cache != null &&
        identical(source, _filteredSource) &&
        q == _filteredQuery &&
        identical(filters, _filteredFilters)) {
      return cache;
    }
    final result = _computeFilteredHistory(source, q, filters);
    if (filters.route.trim().isEmpty) {
      _filteredCache = result;
      _filteredSource = source;
      _filteredQuery = q;
      _filteredFilters = filters;
    } else {
      _filteredCache = null;
    }
    return result;
  }

  List<TransferHistoryTableData> _computeFilteredHistory(
      List<TransferHistoryTableData> source,
      String q,
      HistoryFilterState filters) {
    return source.where((entry) {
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
      if (filters.category != HistoryCategory.all) {
        final ext = entry.fileName.contains('.')
            ? entry.fileName.split('.').last.toLowerCase()
            : '';
        if (filters.category == HistoryCategory.images) {
          if (!const {'jpg', 'jpeg', 'png', 'webp', 'bmp', 'heic', 'gif'}
              .contains(ext)) {
            return false;
          }
        } else if (filters.category == HistoryCategory.videos) {
          if (!const {'mp4', 'mkv', 'mov', 'avi', 'webm'}.contains(ext)) {
            return false;
          }
        } else if (filters.category == HistoryCategory.audio) {
          if (!const {'mp3', 'wav', 'm4a', 'aac', 'flac'}.contains(ext)) {
            return false;
          }
        } else if (filters.category == HistoryCategory.documents) {
          if (!const {
            'pdf',
            'doc',
            'docx',
            'txt',
            'csv',
            'xls',
            'xlsx',
            'ppt',
            'pptx',
            'md'
          }.contains(ext)) {
            return false;
          }
        } else if (filters.category == HistoryCategory.archives) {
          if (!const {'zip', 'rar', '7z', 'tar', 'gz'}.contains(ext)) {
            return false;
          }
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
    _initAutoResumeListeners();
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
      Zap.log('HistoryFeatureState: clearHistory failed: $e');
      ErrorFeedbackMapper.showToast(
        e,
        fallbackTitle: AppCopy.text('ui111d6118'),
        fallbackDetail: AppCopy.text('ui743c7de0'),
      );
    }
  }

  void updateFilters(HistoryFilterState next) {
    filterState.value = next;
  }

  void clearFilters() {
    filterState.value = const HistoryFilterState();
  }

  void refreshHistory() {
    unawaited(loadHistory());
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
      final metadata = metadataFor(item);
      final source = metadata?.sourcePath ?? item.filePath;
      final recoverable = ForegroundServiceManager.isRunning ||
          _metadataService.sourceReferencedElsewhere(source, item.id) ||
          Zap.isRegistered<TransferRecoveryService>() &&
              Zap.find<TransferRecoveryService>().jobs.any(
                  (job) => job.files.any((file) => file.filePath == source));
      if (item.isSender &&
          !recoverable &&
          metadata?.contentKind != ShareContentKind.file) {
        await ShareContentService.cleanupSource(
            metadata?.sourcePath ?? item.filePath);
      }
      _metadataService.removeHistory(item.id);
      AppToast.success(
        deleteFile ? AppCopy.text('ui3f5decad') : AppCopy.text('uifd4a0565'),
      );
    } catch (e) {
      ErrorFeedbackMapper.showToast(
        e,
        fallbackTitle: AppCopy.text('uid85891e0'),
        fallbackDetail: AppCopy.text('ui743c7de0'),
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
        Zap.log('HistoryFeatureState: history stream failed: $error');
      },
    );

    _recentHistorySubscription =
        _historyService.watchTerminalHistory(limit: _recentHistoryLimit).listen(
      (entries) {
        recentTerminalHistory.assignAll(entries);
      },
      onError: (Object error, StackTrace stackTrace) {
        Zap.log('HistoryFeatureState: recent history stream failed: $error');
      },
    );
  }

  @override
  void onClose() {
    _historySubscription?.cancel();
    _recentHistorySubscription?.cancel();
    _devicesResumeSub?.cancel();
    _friendsResumeSub?.cancel();
    super.onClose();
  }
}
