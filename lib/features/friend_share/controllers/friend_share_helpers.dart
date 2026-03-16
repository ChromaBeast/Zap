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
      'detail': null,
      'actionLabel': null,
      'action': null,
    };
  }

  void _update(String id,
      {String? status, double? progress, String? detail}) {
    final t = _transfers[id];
    if (t == null) return;
    if (status != null) t['status'] = status;
    if (progress != null) t['progress'] = progress;
    if (detail != null) t['detail'] = detail;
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

  void _setAction(String id, {String? label, VoidCallback? action}) {
    final t = _transfers[id];
    if (t == null) return;
    if (label == null || action == null) {
      t.remove('actionLabel');
      t.remove('action');
    } else {
      t['actionLabel'] = label;
      t['action'] = action;
    }
    _transfers.refresh();
  }

  String _newTransferId([int? index]) {
    final base = DateTime.now().microsecondsSinceEpoch;
    _transferSequence = (_transferSequence + 1) % 1000000;
    final suffix = index != null ? '_$index' : '';
    return 'fs_${base}_${_transferSequence}$suffix';
  }
}
