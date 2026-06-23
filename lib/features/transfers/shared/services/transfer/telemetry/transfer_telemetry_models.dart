part of 'transfer_telemetry_service.dart';

/// Transfer route types for telemetry.
enum TelemetryRouteType {
  lanSocket,
  nearbyNative,
  nearbyCompat,
  webrtcDirect,
  webrtcRelay,
  unknown,
}

/// Transfer outcome for telemetry.
enum TelemetryTransferOutcome {
  success,
  failed,
  cancelled,
  timeout,
}

/// Metrics for a single transfer.
class TransferTelemetryEvent {
  const TransferTelemetryEvent({
    required this.transferId,
    required this.routeType,
    required this.fileSizeBytes,
    required this.durationMs,
    required this.outcome,
    required this.bytesTransferred,
    this.errorCode,
    this.routeSelectionMs,
    this.connectionMs,
    this.firstByteMs,
    this.averageThroughputBps,
    this.peakThroughputBps,
    this.retryCount,
    this.isResume,
    this.deviceDistance,
  });

  final String transferId;
  final TelemetryRouteType routeType;
  final int fileSizeBytes;
  final int durationMs;
  final TelemetryTransferOutcome outcome;
  final int bytesTransferred;
  final String? errorCode;
  final int? routeSelectionMs;
  final int? connectionMs;
  final int? firstByteMs;
  final double? averageThroughputBps;
  final double? peakThroughputBps;
  final int? retryCount;
  final bool? isResume;
  final double? deviceDistance;

  Map<String, dynamic> toMap() {
    return {
      'transferId': transferId,
      'routeType': routeType.name,
      'fileSizeBytes': fileSizeBytes,
      'durationMs': durationMs,
      'outcome': outcome.name,
      'bytesTransferred': bytesTransferred,
      if (errorCode != null) 'errorCode': errorCode,
      if (routeSelectionMs != null) 'routeSelectionMs': routeSelectionMs,
      if (connectionMs != null) 'connectionMs': connectionMs,
      if (firstByteMs != null) 'firstByteMs': firstByteMs,
      if (averageThroughputBps != null)
        'averageThroughputBps': averageThroughputBps,
      if (peakThroughputBps != null) 'peakThroughputBps': peakThroughputBps,
      if (retryCount != null) 'retryCount': retryCount,
      if (isResume != null) 'isResume': isResume,
      if (deviceDistance != null) 'deviceDistance': deviceDistance,
    };
  }
}

/// Aggregated metrics for a time period.
class AggregatedTelemetryMetrics {
  AggregatedTelemetryMetrics({
    required this.periodStart,
    required this.periodEnd,
  });

  final DateTime periodStart;
  final DateTime periodEnd;

  int totalTransfers = 0;
  int successfulTransfers = 0;
  int failedTransfers = 0;
  int cancelledTransfers = 0;
  int totalBytesTransferred = 0;
  int totalDurationMs = 0;

  final Map<TelemetryRouteType, int> transfersByRoute = {};
  final Map<TelemetryRouteType, int> bytesByRoute = {};
  final Map<String, int> errorsByCode = {};

  double get successRate =>
      totalTransfers > 0 ? successfulTransfers / totalTransfers : 0.0;

  double get averageThroughputBps => totalDurationMs > 0
      ? (totalBytesTransferred / totalDurationMs) * 1000
      : 0.0;

  void recordEvent(TransferTelemetryEvent event) {
    totalTransfers++;
    totalBytesTransferred += event.bytesTransferred;
    totalDurationMs += event.durationMs;

    switch (event.outcome) {
      case TelemetryTransferOutcome.success:
        successfulTransfers++;
        break;
      case TelemetryTransferOutcome.failed:
        failedTransfers++;
        if (event.errorCode != null) {
          errorsByCode[event.errorCode!] =
              (errorsByCode[event.errorCode] ?? 0) + 1;
        }
        break;
      case TelemetryTransferOutcome.cancelled:
        cancelledTransfers++;
        break;
      case TelemetryTransferOutcome.timeout:
        failedTransfers++;
        break;
    }

    transfersByRoute[event.routeType] =
        (transfersByRoute[event.routeType] ?? 0) + 1;
    bytesByRoute[event.routeType] =
        (bytesByRoute[event.routeType] ?? 0) + event.bytesTransferred;
  }

  Map<String, dynamic> toMap() {
    return {
      'periodStart': periodStart.toIso8601String(),
      'periodEnd': periodEnd.toIso8601String(),
      'totalTransfers': totalTransfers,
      'successfulTransfers': successfulTransfers,
      'failedTransfers': failedTransfers,
      'cancelledTransfers': cancelledTransfers,
      'totalBytesTransferred': totalBytesTransferred,
      'totalDurationMs': totalDurationMs,
      'successRate': successRate,
      'averageThroughputBps': averageThroughputBps,
      'transfersByRoute': transfersByRoute.map((k, v) => MapEntry(k.name, v)),
      'bytesByRoute': bytesByRoute.map((k, v) => MapEntry(k.name, v)),
      'errorsByCode': errorsByCode,
    };
  }
}
