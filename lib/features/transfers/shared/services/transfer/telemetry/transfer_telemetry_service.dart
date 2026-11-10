import 'dart:async';

import 'package:zap/shared/state/zap.dart';

part 'transfer_telemetry_models.dart';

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

  /// Maximum number of per-step records retained for a single active session.
  /// Without this the list grows for the whole transfer, and high-frequency
  /// steps can retain thousands of records that nothing ever reads.
  static const int _maxSessionEvents = 200;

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
    if (session.events.length > _maxSessionEvents) {
      session.events.removeRange(0, session.events.length - _maxSessionEvents);
    }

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
      // Transfer controllers report a finished transfer as 'completed'; only
      // legacy callers use 'success'. Both must count as a success.
      outcome: (outcome == 'success' || outcome == 'completed')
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
