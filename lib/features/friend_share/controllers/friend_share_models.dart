part of 'friend_share_controller.dart';

class _QueuedFriendTransfer {
  final List<_BatchFileDescriptor> descriptors;
  final String friendUid;
  final String? friendName;
  final Completer<void> completer;

  _QueuedFriendTransfer({
    required this.descriptors,
    required this.friendUid,
    required this.friendName,
    required this.completer,
  });
}

class _BatchFileDescriptor {
  final PlatformFile file;
  final String transferId;

  _BatchFileDescriptor({
    required this.file,
    required this.transferId,
  });
}

class _IncomingFileDescriptor {
  final String fileName;
  final int fileSize;
  final String? senderTransferId;

  _IncomingFileDescriptor({
    required this.fileName,
    required this.fileSize,
    this.senderTransferId,
  });
}
