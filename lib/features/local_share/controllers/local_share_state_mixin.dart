part of 'local_share_controller.dart';

mixin _LocalShareStateMixin on GetxController {
  abstract final WebRTCManager _webRTCManager;
  abstract final AuthService _authService;
  abstract final DeviceService _deviceService;
  abstract final TransferSessionService _sessionService;

  final _transfers = <String, Map<String, dynamic>>{}.obs;
  List<Map<String, dynamic>> get transfers => _transfers.values.toList();

  final Map<String, DateTime> _lastNudgeTimes = {};
  static const int _nudgeDebounceSeconds = 30;

  void _addTransfer(String id, String fileName, {required bool isDownload}) {
    if (_transfers.length >= 10) {
      _transfers.remove(_transfers.keys.first);
    }
    _transfers[id] = {
      'id': id,
      'fileName': fileName,
      'status': 'Connecting...',
      'progress': 0.0,
      'isDownload': isDownload,
      'detail': null,
    };
  }

  void _update(String id, {String? status, double? progress, String? detail}) {
    final t = _transfers[id];
    if (t == null) return;
    if (status != null) t['status'] = status;
    if (progress != null) t['progress'] = progress;
    if (detail != null) t['detail'] = detail;
    _transfers.refresh();
  }

  void _scheduleCleanup(String id) {
    Future.delayed(const Duration(seconds: 30), () => _transfers.remove(id));
  }

  String? _activeTransferId() {
    for (final entry in _transfers.entries) {
      final status = entry.value['status'] as String? ?? '';
      if (!_isTerminalStatus(status)) {
        return entry.key;
      }
    }
    return null;
  }

  bool _isTerminalStatus(String status) {
    final lower = status.toLowerCase();
    return lower.startsWith('completed') ||
        lower.startsWith('cancelled') ||
        lower.startsWith('failed') ||
        lower.startsWith('rejected') ||
        lower.startsWith('no response') ||
        lower.startsWith('rate limited') ||
        lower.contains('timed out');
  }
}
