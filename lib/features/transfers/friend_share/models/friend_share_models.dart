part of '../controllers/friend_share_controller.dart';

class _BatchFileDescriptor {
  final ShareableFile file;
  final String transferId;
  String? checksumSha256;
  Future<String?>? checksumFuture;

  _BatchFileDescriptor({
    required this.file,
    required this.transferId,
  });
}

class _QueuedFriendTransfer {
  final List<_BatchFileDescriptor> descriptors;
  final String friendUid;
  final String? friendName;
  final Completer<void> completer;
  _QueuedFriendTransfer({
    required this.descriptors,
    required this.friendUid,
    this.friendName,
    required this.completer,
  });
}
