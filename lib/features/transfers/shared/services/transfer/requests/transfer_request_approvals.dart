import 'package:zap/features/transfers/shared/services/networking/webrtc/models/webrtc_incoming_approvals.dart';
import 'package:zap/features/transfers/shared/services/transfer/requests/transfer_request_service.dart';

/// The id a file of [request] goes by on this device: the sender's own, or a
/// fixed stand-in when an older sender left it out.
String receiveRowId(TransferRequest request, String? transferId, int index) =>
    transferId ?? 'recv_${request.id}_$index';

/// The files a user approved in [request], for the receiver to match against
/// incoming metadata. [accepted] narrows it to the files they picked.
List<ApprovedIncomingFile> approvedIncomingFiles(
  TransferRequest request, [
  List<TransferRequestFile>? accepted,
]) {
  final files = accepted ?? request.files;
  if (files.isNotEmpty) {
    return [
      for (final (index, file) in files.indexed)
        ApprovedIncomingFile(
          fileName: file.fileName,
          size: file.fileSize,
          transferId: file.senderTransferId,
          rowId: receiveRowId(request, file.senderTransferId, index),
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
      rowId: receiveRowId(request, request.senderTransferId, 0),
    ),
  ];
}
