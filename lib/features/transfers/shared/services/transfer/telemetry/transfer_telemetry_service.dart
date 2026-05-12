import 'dart:async';

import 'package:zap/shared/state/app_runtime.dart';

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

/// Service for collecting and reporting transfer telemetry.
///
/// Collects metrics on transfer performance, success rates,
/// and route selection to help identify issues and optimize
/// the transfer experience.
class TransferTelemetryService extends AppResource {
  TransferTelemetryService({
    this.enableReporting = true,
    this.maxEvents = 1000,
  });

  /// Whether telemetry reporting is enabled.
  final bool enableReporting;

  /// Maximum number of events to keep in memory.
  final int maxEvents;

  /// In-memory event buffer.
  final List<TransferTelemetryEvent> _events = [];

  /// Active transfer sessions (transferId -> session data).
  final Map<String, _TelemetrySession> _activeSessions = {};

  /// Stream controller for real-time metrics.
  final _metricsController =
      StreamController<TransferTelemetryEvent>.broadcast();

  /// Stream of telemetry events.
  Stream<TransferTelemetryEvent> get events => _metricsController.stream;

  /// Starts tracking a transfer session.
  void start(
    String transferId, {
    String? type,
    Map<String, dynamic>? context,
  }) {
    _activeSessions[transferId] = _TelemetrySession(
      startTime: DateTime.now(),
      type: type,
      context: context,
      events: [],
    );
    Zap.log('TransferTelemetry: $transferId started (type=$type)');
  }

  /// Records an event during a transfer.
  void event(
    String transferId,
    String step, {
    Map<String, dynamic>? data,
  }) {
    final session = _activeSessions[transferId];
    if (session == null) return;

    session.events.add(_TelemetryEventRecord(
      step: step,
      timestamp: DateTime.now(),
      data: data,
    ));

    Zap.log('TransferTelemetry: $transferId $step ${data ?? ''}');
  }

  /// Ends tracking for a transfer session.
  void end(
    String transferId,
    String outcome, {
    Map<String, dynamic>? data,
  }) {
    final session = _activeSessions.remove(transferId);
    if (session == null) return;

    final durationMs =
        DateTime.now().difference(session.startTime).inMilliseconds;

    final event = TransferTelemetryEvent(
      transferId: transferId,
      routeType: TelemetryRouteType.unknown,
      fileSizeBytes: 0,
      durationMs: durationMs,
      outcome: outcome == 'success'
          ? TelemetryTransferOutcome.success
          : outcome == 'cancelled'
              ? TelemetryTransferOutcome.cancelled
              : TelemetryTransferOutcome.failed,
      bytesTransferred: 0,
      errorCode: outcome == 'failed' ? outcome : null,
    );

    _addEvent(event);
    Zap.log('TransferTelemetry: $transferId ended ($outcome) ${data ?? ''}');
  }

  void _addEvent(TransferTelemetryEvent event) {
    _events.add(event);

    // Trim old events if over limit
    while (_events.length > maxEvents) {
      _events.removeAt(0);
    }

    // Emit to stream
    _metricsController.add(event);

    // Log for debugging
    Zap.log(
      'TransferTelemetry: ${event.routeType.name} ${event.outcome.name} '
      '${event.bytesTransferred} bytes in ${event.durationMs}ms '
      '(${event.averageThroughputBps?.toStringAsFixed(0) ?? '?'} B/s)',
    );
  }

  /// Gets aggregated metrics for a time period.
  AggregatedTelemetryMetrics getAggregatedMetrics({
    DateTime? periodStart,
    DateTime? periodEnd,
  }) {
    final start =
        periodStart ?? DateTime.now().subtract(const Duration(days: 7));
    final end = periodEnd ?? DateTime.now();

    final metrics = AggregatedTelemetryMetrics(
      periodStart: start,
      periodEnd: end,
    );

    for (final event in _events) {
      // Note: In production, we'd filter by timestamp
      metrics.recordEvent(event);
    }

    return metrics;
  }

  /// Gets recent events.
  List<TransferTelemetryEvent> getRecentEvents({int limit = 100}) {
    return _events.reversed.take(limit).toList(growable: false);
  }

  /// Clears all stored events.
  void clearEvents() {
    _events.clear();
  }

  @override
  void onClose() {
    _metricsController.close();
    super.onClose();
  }
}

/// Internal session tracking for active transfers.
class _TelemetrySession {
  _TelemetrySession({
    required this.startTime,
    this.type,
    this.context,
    required this.events,
  });

  final DateTime startTime;
  final String? type;
  final Map<String, dynamic>? context;
  final List<_TelemetryEventRecord> events;
}

/// Internal event record for session tracking.
class _TelemetryEventRecord {
  _TelemetryEventRecord({
    required this.step,
    required this.timestamp,
    this.data,
  });

  final String step;
  final DateTime timestamp;
  final Map<String, dynamic>? data;
}
