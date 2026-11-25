import 'package:zap/shared/database/database.dart';
import 'package:zap/shared/models/transfer_outcome.dart';

enum HistoryDirectionFilter {
  all,
  sent,
  received,
}

enum HistoryStatusFilter {
  all,
  success,
  failed,
  pending,
}

enum HistoryCategory {
  all,
  images,
  videos,
  audio,
  documents,
  archives,
}

class HistoryFilterState {
  const HistoryFilterState({
    this.direction = HistoryDirectionFilter.all,
    this.status = HistoryStatusFilter.all,
    this.category = HistoryCategory.all,
    this.route = '',
    this.from,
    this.to,
  });

  final HistoryDirectionFilter direction;
  final HistoryStatusFilter status;
  final HistoryCategory category;
  final String route;
  final DateTime? from;
  final DateTime? to;

  /// True when any filter narrows the list (search is tracked separately).
  bool get isActive =>
      direction != HistoryDirectionFilter.all ||
      status != HistoryStatusFilter.all ||
      category != HistoryCategory.all ||
      route.trim().isNotEmpty ||
      from != null ||
      to != null;

  HistoryFilterState copyWith({
    HistoryDirectionFilter? direction,
    HistoryStatusFilter? status,
    HistoryCategory? category,
    String? route,
    DateTime? from,
    DateTime? to,
    bool clearDates = false,
  }) {
    return HistoryFilterState(
      direction: direction ?? this.direction,
      status: status ?? this.status,
      category: category ?? this.category,
      route: route ?? this.route,
      from: clearDates ? null : (from ?? this.from),
      to: clearDates ? null : (to ?? this.to),
    );
  }
}

class HistoryBulkSelectionState {
  const HistoryBulkSelectionState({
    this.enabled = false,
    this.ids = const <String>{},
  });

  final bool enabled;
  final Set<String> ids;

  HistoryBulkSelectionState copyWith({
    bool? enabled,
    Set<String>? ids,
  }) {
    return HistoryBulkSelectionState(
      enabled: enabled ?? this.enabled,
      ids: ids ?? this.ids,
    );
  }
}

class HistoryAnalyticsSnapshot {
  const HistoryAnalyticsSnapshot({
    required this.total,
    required this.sentCount,
    required this.receivedCount,
    required this.totalBytes,
    required this.successCount,
    required this.failureCount,
    required this.trendDeltaCount,
    required this.trendPercent,
  });

  final int total;
  final int sentCount;
  final int receivedCount;
  final int totalBytes;
  final int successCount;
  final int failureCount;
  final int trendDeltaCount;
  final double trendPercent;

  factory HistoryAnalyticsSnapshot.fromEntries(
    List<TransferHistoryTableData> entries,
  ) {
    var sent = 0;
    var received = 0;
    var success = 0;
    var failed = 0;
    var bytes = 0;
    var currentWindowCount = 0;
    var previousWindowCount = 0;
    final now = DateTime.now();
    final currentWindowStart = now.subtract(const Duration(days: 7));
    final previousWindowStart = now.subtract(const Duration(days: 14));
    for (final entry in entries) {
      if (entry.isSender) {
        sent += 1;
      } else {
        received += 1;
      }
      bytes += entry.fileSize;
      final outcome = parseTransferOutcome(entry.status);
      // Pending or unrecognised rows count toward neither bucket.
      if (outcome?.isSuccess == true) {
        success += 1;
      } else if (outcome != null) {
        failed += 1;
      }
      if (entry.timestamp.isAfter(currentWindowStart)) {
        currentWindowCount += 1;
      } else if (entry.timestamp.isAfter(previousWindowStart)) {
        previousWindowCount += 1;
      }
    }
    final trendDelta = currentWindowCount - previousWindowCount;
    final trendPercent = previousWindowCount == 0
        ? (currentWindowCount > 0 ? 100.0 : 0.0)
        : (trendDelta / previousWindowCount) * 100.0;
    return HistoryAnalyticsSnapshot(
      total: entries.length,
      sentCount: sent,
      receivedCount: received,
      totalBytes: bytes,
      successCount: success,
      failureCount: failed,
      trendDeltaCount: trendDelta,
      trendPercent: trendPercent,
    );
  }
}
