import 'package:get/get.dart';

class TransferTelemetryService extends GetxService {
  final Map<String, DateTime> _startTimes = {};
  final List<Map<String, dynamic>> _events = [];

  void start(String transferId,
      {required String type, Map<String, dynamic>? context}) {
    _startTimes[transferId] = DateTime.now();
    _log(transferId, 'start', {
      'type': type,
      if (context != null) ...context,
    });
  }

  void event(String transferId, String step,
      {Map<String, dynamic>? data}) {
    _log(transferId, step, data);
  }

  void end(String transferId, String outcome,
      {Map<String, dynamic>? data}) {
    final start = _startTimes.remove(transferId);
    final elapsedMs =
        start == null ? null : DateTime.now().difference(start).inMilliseconds;
    _log(transferId, 'end', {
      'outcome': outcome,
      if (elapsedMs != null) 'elapsedMs': elapsedMs,
      if (data != null) ...data,
    });
  }

  List<Map<String, dynamic>> get events => List.unmodifiable(_events);

  void _log(String transferId, String step, Map<String, dynamic>? data) {
    final event = <String, dynamic>{
      'transferId': transferId,
      'step': step,
      'timestamp': DateTime.now().toIso8601String(),
      if (data != null) ...data,
    };
    _events.add(event);
    Get.log('TransferTelemetry: $event');
  }
}

