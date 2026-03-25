enum WebRTCTransferAdmissionKind {
  send,
  receive,
  batch,
  unknown,
}

class WebRTCTransferAdmission {
  const WebRTCTransferAdmission({
    required this.context,
    required this.kind,
    this.transferId,
  });

  final String context;
  final WebRTCTransferAdmissionKind kind;
  final String? transferId;
}
