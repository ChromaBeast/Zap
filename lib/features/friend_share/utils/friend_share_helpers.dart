part of '../controllers/friend_share_controller.dart';

extension FriendShareHelpers on FriendShareController {
  void _addTransfer(String id, String fileName, {required bool isDownload}) {
    if (_transfers.length >= 10) {
      _transfers.remove(_transfers.keys.first);
    }
    _transfers[id] = ActiveTransfer(
      id: id,
      fileName: fileName,
      status: 'Initialising...',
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
    Future.delayed(const Duration(seconds: 30), () async {
      _transfers.remove(id);
      if (Get.isRegistered<NotificationService>()) {
        await Get.find<NotificationService>().cancelTransferNotification(id);
      }
    });
  }

  void _setActions(String id,
      {String? primaryLabel,
      VoidCallback? primaryAction,
      String? secondaryLabel,
      VoidCallback? secondaryAction}) {
    final t = _transfers[id];
    if (t == null) return;
    if (primaryLabel == null || primaryAction == null) {
      _transfers[id] = t.copyWith(clearActions: true);
    } else {
      _transfers[id] = t.copyWith(
        actionLabel: primaryLabel,
        action: primaryAction,
        secondaryActionLabel: secondaryLabel,
        secondaryAction: secondaryAction,
      );
    }
  }

  void _setAction(String id, {String? label, VoidCallback? action}) {
    _setActions(
      id,
      primaryLabel: label,
      primaryAction: action,
    );
  }

  String _newTransferId([int? index]) {
    final base = DateTime.now().microsecondsSinceEpoch;
    _transferSequence = (_transferSequence + 1) % 1000000;
    final suffix = index != null ? '_$index' : '';
    return 'fs_${base}_$_transferSequence$suffix';
  }

  Future<String?> _ensureChecksum(_BatchFileDescriptor descriptor) async {
    final existing = descriptor.checksumSha256;
    if (existing != null && existing.isNotEmpty) {
      return existing;
    }
    final checksum = await TransferChecksum.sha256ForShareableFile(descriptor.file);
    descriptor.checksumSha256 = checksum;
    return checksum;
  }

  List<_BatchFileDescriptor> _acceptedDescriptorsForRequest(
    TransferRequest request,
    List<_BatchFileDescriptor> descriptors,
  ) {
    final acceptedIds = request.acceptedSenderTransferIds.toSet();
    if (acceptedIds.isEmpty) {
      return descriptors;
    }
    return descriptors
        .where((descriptor) => acceptedIds.contains(descriptor.transferId))
        .toList(growable: false);
  }
}
