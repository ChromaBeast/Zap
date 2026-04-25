import 'package:zap/shared/database/database.dart';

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

class HistoryFilterState {
  const HistoryFilterState({
    this.direction = HistoryDirectionFilter.all,
    this.status = HistoryStatusFilter.all,
    this.route = '',
    this.from,
    this.to,
  });

  final HistoryDirectionFilter direction;
  final HistoryStatusFilter status;
  final String route;
  final DateTime? from;
  final DateTime? to;

  HistoryFilterState copyWith({
    HistoryDirectionFilter? direction,
    HistoryStatusFilter? status,
    String? route,
    DateTime? from,
    DateTime? to,
    bool clearDates = false,
  }) {
    return HistoryFilterState(
      direction: direction ?? this.direction,
      status: status ?? this.status,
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
  });

  final int total;
  final int sentCount;
  final int receivedCount;
  final int totalBytes;
  final int successCount;
  final int failureCount;

  factory HistoryAnalyticsSnapshot.fromEntries(
    List<TransferHistoryTableData> entries,
  ) {
    var sent = 0;
    var received = 0;
    var success = 0;
    var failed = 0;
    var bytes = 0;
    for (final entry in entries) {
      if (entry.isSender) {
        sent += 1;
      } else {
        received += 1;
      }
      bytes += entry.fileSize;
      final status = entry.status.toLowerCase();
      if (status == 'completed' || status == 'accepted') {
        success += 1;
      } else if (status == 'failed' ||
          status == 'cancelled' ||
          status == 'timedout' ||
          status == 'timeout') {
        failed += 1;
      }
    }
    return HistoryAnalyticsSnapshot(
      total: entries.length,
      sentCount: sent,
      receivedCount: received,
      totalBytes: bytes,
      successCount: success,
      failureCount: failed,
    );
  }
}
