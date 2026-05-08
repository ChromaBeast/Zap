import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/features/transfers/shared/services/transfer/models/transfer_runtime_models.dart';
import 'package:zap/features/transfers/shared/services/transfer/telemetry/transfer_diagnostics_policy.dart';

class TransferTelemetryService extends AppResource {
  static const _defaultMaxEvents = 256;

  final int _maxEvents;
  final Map<String, DateTime> _startTimes = {};
  final Map<String, DateTime> _lastEventTimes = {};
  final Map<String, Map<String, dynamic>> _startContexts = {};
  final List<TransferTelemetryEvent> _events = [];

  TransferTelemetryService({int maxEvents = _defaultMaxEvents})
      : _maxEvents = maxEvents;

  void start(String transferId,
      {required String type, Map<String, dynamic>? context}) {
    final now = DateTime.now();
    _startTimes[transferId] = now;
    _lastEventTimes[transferId] = now;
    _startContexts[transferId] = context == null
        ? <String, dynamic>{}
        : Map<String, dynamic>.from(context);
    _log(
        transferId,
        'start',
        {
          'type': type,
          if (context != null) ...context,
        },
        timestamp: now);
  }

  void event(String transferId, String step, {Map<String, dynamic>? data}) {
    _log(transferId, step, data);
  }

  void end(String transferId, String outcome, {Map<String, dynamic>? data}) {
    final now = DateTime.now();
    final start = _startTimes[transferId];
    final previous = _lastEventTimes[transferId];
    final context = _startContexts[transferId];
    final elapsedMs =
        start == null ? null : now.difference(start).inMilliseconds;
    final averageMbps = _averageMbpsFor(
      elapsedMs: elapsedMs,
      context: context,
      data: data,
    );
    _log(
        transferId,
        'end',
        {
          'outcome': outcome,
          if (elapsedMs != null) 'elapsedMs': elapsedMs,
          if (averageMbps != null) 'averageMbps': averageMbps,
          if (data != null) ...data,
        },
        timestamp: now,
        startOverride: start,
        previousOverride: previous);
    _startTimes.remove(transferId);
    _lastEventTimes.remove(transferId);
    _startContexts.remove(transferId);
  }

  List<TransferTelemetryEvent> get events => List.unmodifiable(_events);

  double? _averageMbpsFor({
    required int? elapsedMs,
    Map<String, dynamic>? context,
    Map<String, dynamic>? data,
  }) {
    if (elapsedMs == null || elapsedMs <= 0) return null;
    final fileSize = _readIntish(data?['fileSize']) ??
        _readIntish(context?['fileSize']) ??
        _readIntish(data?['bytesSent']) ??
        _readIntish(data?['bytesReceived']);
    if (fileSize == null || fileSize <= 0) return null;
    final bitsPerSecond = (fileSize * 8 * 1000) / elapsedMs;
    return double.parse((bitsPerSecond / 1000000).toStringAsFixed(2));
  }

  int? _readIntish(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }

  void _log(
    String transferId,
    String step,
    Map<String, dynamic>? data, {
    DateTime? timestamp,
    DateTime? startOverride,
    DateTime? previousOverride,
  }) {
    final now = timestamp ?? DateTime.now();
    final start = startOverride ?? _startTimes[transferId];
    final previous = previousOverride ?? _lastEventTimes[transferId];
    final enrichedData = <String, dynamic>{
      if (start != null) 'sinceStartMs': now.difference(start).inMilliseconds,
      if (previous != null)
        'sincePreviousMs': now.difference(previous).inMilliseconds,
      if (data != null) ...Map<String, dynamic>.from(data),
    };
    final event = TransferTelemetryEvent(
      transferId: transferId,
      step: step,
      timestamp: now,
      data: enrichedData,
    );
    _events.add(event);
    if (_events.length > _maxEvents) {
      _events.removeRange(0, _events.length - _maxEvents);
    }
    _lastEventTimes[transferId] = now;
    final sanitizedData = TransferDiagnosticsPolicy.sanitizePayload(
      event.data,
      transferId: transferId,
    );
    AppResources.log('TransferTelemetry: ${TransferTelemetryEvent(
      transferId: TransferDiagnosticsPolicy.publicId(transferId),
      step: step,
      timestamp: now,
      data: sanitizedData,
    ).toJson()}');
  }
}
