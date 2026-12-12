import 'package:zap/l10n/app_copy.dart';
import 'dart:async';
import 'package:zap/features/transfers/shared/services/share/share_content_service.dart';
import 'package:zap/shared/services/device/foreground_service_manager.dart';
import 'package:zap/features/transfers/shared/services/transfer/recovery/transfer_recovery_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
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
import 'package:zap/features/transfers/history/models/history_category_match.dart';
import 'package:zap/features/transfers/history/models/history_peer_label.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/shared/models/transfer_outcome.dart';
import 'package:zap/shared/services/system/history/history_presentation.dart';
import 'package:zap/shared/services/system/error/error_feedback.dart';
import 'package:zap/core/widgets/app_toast.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';

part 'history_feature_state_resend.dart';
part 'history_feature_state_activity.dart';
part 'history_feature_state_bulk.dart';
part 'history_feature_state_autoresume.dart';
part 'history_feature_state_filter.dart';
part 'history_feature_state_paging.dart';

class HistoryFeatureState extends AppFeatureState {
  static const int _pageSize = 50;
  static const int _searchChunkSize = 200;
  static const int _recentHistoryLimit = 100;

  // Paging: the watched window grows by [_pageSize] on scroll, and by
  // [_searchChunkSize] while a search/filter needs the older rows.
  int _historyLimit = _pageSize;
  bool _historyExhausted = false;
  bool _closed = false;
  Completer<bool>? _pageLoaded;
  StreamSubscription<String>? _searchSub;
  StreamSubscription<HistoryFilterState>? _filterSub;
  final isLoadingMore = false.signal;
  final isSearchingOlder = false.signal;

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
  // result while its inputs are unchanged. `history.value` is a fresh copy on
  // every read, so the cache keys on the list's revision. The route filter
  // also depends on metadata that is not tracked here, so it is never cached.
  List<TransferHistoryTableData>? _filteredCache;
  int? _filteredRevision;
  String? _filteredQuery;
  HistoryFilterState? _filteredFilters;

  List<TransferHistoryTableData> get filteredHistory {
    final q = searchQuery.value.trim().toLowerCase();
    final filters = filterState.value;
    final revision = history.revision;
    final cache = _filteredCache;
    if (cache != null &&
        revision == _filteredRevision &&
        q == _filteredQuery &&
        identical(filters, _filteredFilters)) {
      return cache;
    }
    final result = _computeFilteredHistory(history.value, q, filters);
    if (filters.route.trim().isEmpty) {
      _filteredCache = result;
      _filteredRevision = revision;
      _filteredQuery = q;
      _filteredFilters = filters;
    } else {
      _filteredCache = null;
    }
    return result;
  }

  /// True when search or any filter narrows the list.
  bool get isNarrowed =>
      searchQuery.value.trim().isNotEmpty || filterState.value.isActive;

  HistoryAnalyticsSnapshot get analytics =>
      HistoryAnalyticsSnapshot.fromEntries(filteredHistory);

  @override
  void onInit() {
    super.onInit();
    _bindHistoryStreams();
    _initAutoResumeListeners();
    _listenForNarrowing();
  }

  Future<void> loadHistory() async {
    final rows = await _historyService.getHistory(limit: _historyLimit);
    _historyExhausted = rows.length < _historyLimit;
    history.value = rows;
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

  /// Clears search and filters (the filtered-zero empty state's action).
  void clearSearchAndFilters() {
    searchQuery.value = '';
    clearFilters();
  }

  void refreshHistory() {
    unawaited(loadHistory());
  }

  /// Removes [item]; returns whether it succeeded. Bulk callers pass
  /// `showToast: false` and report one summary instead.
  Future<bool> removeEntry(
    TransferHistoryTableData item, {
    bool deleteFile = false,
    bool showToast = true,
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
      if (showToast) {
        AppToast.success(
          deleteFile ? AppCopy.text('ui3f5decad') : AppCopy.text('uifd4a0565'),
        );
      }
      return true;
    } catch (e) {
      if (showToast) {
        ErrorFeedbackMapper.showToast(
          e,
          fallbackTitle: AppCopy.text('uid85891e0'),
          fallbackDetail: AppCopy.text('ui743c7de0'),
        );
      } else {
        Zap.log('HistoryFeatureState: removeEntry failed: $e');
      }
      return false;
    }
  }

  Future<bool> _hasFile(TransferHistoryTableData item) {
    return _fileActions.exists(item.filePath);
  }

  void _bindHistoryStreams() {
    _recentHistorySubscription?.cancel();
    _bindHistoryWindow();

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
    _closed = true;
    _historySubscription?.cancel();
    _searchSub?.cancel();
    _filterSub?.cancel();
    _recentHistorySubscription?.cancel();
    _devicesResumeSub?.cancel();
    _friendsResumeSub?.cancel();
    super.onClose();
  }
}
