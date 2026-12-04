import 'package:zap/features/transfers/shared/services/networking/webrtc/models/webrtc_incoming_approvals.dart';
import 'package:zap/features/transfers/shared/services/transfer/requests/transfer_request_service.dart';

/// The files a user approved in [request], for the receiver to match against
/// incoming metadata. [accepted] narrows it to the files they picked.
List<ApprovedIncomingFile> approvedIncomingFiles(
  TransferRequest request, [
  List<TransferRequestFile>? accepted,
]) {
  final files = accepted ?? request.files;
  if (files.isNotEmpty) {
    return [
      for (final file in files)
        ApprovedIncomingFile(
          fileName: file.fileName,
          size: file.fileSize,
          transferId: file.senderTransferId,
        ),
    ];
  }
  final name = request.fileName;
  final size = request.fileSize;
  if (name == null || size == null) return const [];
  return [
    ApprovedIncomingFile(
      fileName: name,
      size: size,
      transferId: request.senderTransferId,
    ),
  ];
}
