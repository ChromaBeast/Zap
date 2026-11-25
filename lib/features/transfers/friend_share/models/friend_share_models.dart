part of '../controllers/friend_share_workflow.dart';

class _BatchFileDescriptor {
  final ShareableFile file;
  final String transferId;
  final String? targetLabel;
  final int? batchIndex;
  final int? batchCount;
  final TransferUiPhase? phase;
  String? checksumSha256;
  Future<String?>? checksumFuture;

  _BatchFileDescriptor({
    required this.file,
    required this.transferId,
    this.targetLabel,
    this.batchIndex,
    this.batchCount,
    this.phase,
  });
}

class _QueuedFriendTransfer {
  final List<_BatchFileDescriptor> descriptors;
  final String friendUid;
  final String? friendName;
  final Completer<void> completer;

  /// True when the user already accepted the offline-recipient prompt before
  /// the job was queued, so preflight must not ask a second time.
  final bool offlineConfirmed;
  _QueuedFriendTransfer({
    required this.descriptors,
    required this.friendUid,
    this.friendName,
    required this.completer,
    this.offlineConfirmed = false,
  });
}
