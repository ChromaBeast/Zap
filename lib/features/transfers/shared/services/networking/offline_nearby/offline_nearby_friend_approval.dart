import 'package:zap/features/transfers/shared/services/transfer/requests/transfer_request_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transport_transfer_support.dart';

/// One file as a friend describes it, in a transfer request or a LAN offer.
class NearbyOfferedFile {
  const NearbyOfferedFile({
    required this.transferId,
    required this.fileName,
    required this.size,
    this.relativePath,
  });

  final String transferId;
  final String fileName;
  final int size;
  final String? relativePath;

  /// Where the file would be saved below the receive folder. Comparing this
  /// covers the name and the path together.
  String get savePath => TransportTransferSupport.buildSafeRelativePath(
      fileName: fileName, relativePath: relativePath);

  bool matches(NearbyOfferedFile other) =>
      transferId == other.transferId &&
      size == other.size &&
      savePath == other.savePath;
}

/// The files the user agreed to receive in [request], read from this
/// account's own copy of it. Its files cannot change once the request exists,
/// so they are what the accept dialog showed. Empty unless [deviceId]
/// accepted the request from [senderUid]. A batch without a recorded choice
/// approves nothing, so the user is asked.
List<NearbyOfferedFile> approvedFriendFiles(
  TransferRequest request, {
  required String senderUid,
  required String deviceId,
}) {
  if (request.status != TransferRequestStatus.accepted ||
      request.senderId != senderUid ||
      request.acceptedDeviceId != deviceId) {
    return const [];
  }
  if (request.files.isEmpty) {
    final id = request.senderTransferId;
    final name = request.fileName;
    final size = request.fileSize;
    if (id == null || name == null || size == null) return const [];
    return [NearbyOfferedFile(transferId: id, fileName: name, size: size)];
  }
  final accepted = request.acceptedSenderTransferIds.toSet();
  return [
    for (final file in request.files)
      if (file.senderTransferId case final String id
          when accepted.contains(id))
        NearbyOfferedFile(
          transferId: id,
          fileName: file.fileName,
          size: file.fileSize,
          relativePath: file.relativePath,
        ),
  ];
}

/// Whether every offered file is one the user approved, unchanged.
bool matchesFriendApproval(
  List<NearbyOfferedFile> offered,
  List<NearbyOfferedFile> approved,
) =>
    offered.isNotEmpty &&
    offered.every((file) => approved.any(file.matches));
