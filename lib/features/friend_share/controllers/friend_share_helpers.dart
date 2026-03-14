part of 'friend_share_controller.dart';

extension FriendShareHelpers on FriendShareController {
  void _addTransfer(String id, String fileName, {required bool isDownload}) {
    if (_transfers.length >= 10) {
      _transfers.remove(_transfers.keys.first);
    }
    _transfers[id] = {
      'id': id,
      'fileName': fileName,
      'status': 'Initialising...',
      'progress': 0.0,
      'isDownload': isDownload,
    };
  }

  void _update(String id, {String? status, double? progress}) {
    final t = _transfers[id];
    if (t == null) return;
    if (status != null) t['status'] = status;
    if (progress != null) t['progress'] = progress;
    _transfers.refresh();
  }

  void _updateBatchStatus(List<_BatchFileDescriptor> descriptors, String status) {
    for (final desc in descriptors) {
      _update(desc.transferId, status: status);
    }
  }

  void _scheduleCleanup(String id) {
    Future.delayed(const Duration(seconds: 30), () => _transfers.remove(id));
  }
}
