part of '../local_share_controller.dart';

mixin _LocalShareStateMixin on GetxController {
  abstract final WebRTCManager _webRTCManager;
  abstract final AuthService _authService;
  abstract final DeviceService _deviceService;
  abstract final TransferSessionService _sessionService;

  final _transfers = <String, ActiveTransfer>{}.obs;
  List<ActiveTransfer> get transfers => _transfers.values.toList();

  final Map<String, DateTime> _lastNudgeTimes = {};
  static const int _nudgeDebounceSeconds = 30;

  void _addTransfer(String id, String fileName, {required bool isDownload}) {
    if (_transfers.length >= 10) {
      _transfers.remove(_transfers.keys.first);
    }
    _transfers[id] = ActiveTransfer(
      id: id,
      fileName: fileName,
      status: 'Connecting...',
      progress: 0.0,
      isDownload: isDownload,
    );
  }

  void _update(String id, {String? status, double? progress, String? detail}) {
    final t = _transfers[id];
    if (t == null) return;
    _transfers[id] =
        t.copyWith(status: status, progress: progress, detail: detail);
  }

  void _scheduleCleanup(String id) {
    Future.delayed(const Duration(seconds: 30), () => _transfers.remove(id));
  }

  String? _activeTransferId() {
    for (final entry in _transfers.entries) {
      if (!TransferStringUtils.isTerminalStatus(entry.value.status)) {
        return entry.key;
      }
    }
    return null;
  }
}
