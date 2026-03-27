part of '../remote_share_controller.dart';

class _DirectTransferBatchEntry {
  final ShareableFile file;
  final String transferId;
  String? checksumSha256;
  Future<String?>? checksumFuture;

  _DirectTransferBatchEntry({
    required this.file,
    required this.transferId,
  });
}

bool _shouldSkipDirectTransferChecksum(
  _RemoteShareStateMixin controller, {
  required String targetUid,
  required bool sameLocalNetwork,
}) {
  final myUid = controller._authService.currentUser?.uid;
  return sameLocalNetwork && myUid != null && myUid == targetUid;
}

void _primeDirectTransferChecksum(_DirectTransferBatchEntry entry) {
  entry.checksumFuture ??= TransferChecksum.sha256ForShareableFile(entry.file);
}

Future<String?> _resolveDirectTransferChecksum(
  _DirectTransferBatchEntry entry,
) async {
  final existing = entry.checksumSha256;
  if (existing != null && existing.isNotEmpty) {
    return existing;
  }
  final checksum =
      await (entry.checksumFuture ??= TransferChecksum.sha256ForShareableFile(
    entry.file,
  ));
  entry.checksumSha256 = checksum;
  return checksum;
}
