/// Strongly typed control channel message for Nearby Native Transport service.
class NearbyNativePayloadMessage {
  final String? type;
  final int? payloadId;
  final String? transferId;
  final String? fileName;
  final String? relativePath;
  final int? size;
  final String? sha256;
  final String? status;
  final String? reason;
  final Map<String, dynamic> raw;

  const NearbyNativePayloadMessage({
    this.type,
    this.payloadId,
    this.transferId,
    this.fileName,
    this.relativePath,
    this.size,
    this.sha256,
    this.status,
    this.reason,
    this.raw = const <String, dynamic>{},
  });

  factory NearbyNativePayloadMessage.fromMap(Map<String, dynamic> map) {
    return NearbyNativePayloadMessage(
      type: map['type']?.toString(),
      payloadId: (map['payloadId'] as num?)?.toInt(),
      transferId: map['transferId']?.toString(),
      fileName: map['fileName']?.toString(),
      relativePath: map['relativePath']?.toString(),
      size: (map['size'] as num?)?.toInt(),
      sha256: map['sha256']?.toString(),
      status: map['status']?.toString(),
      reason: map['reason']?.toString(),
      raw: map,
    );
  }

  dynamic operator [](String key) => raw[key];

  Map<String, dynamic> toMap() {
    if (raw.isNotEmpty) return raw;
    return <String, dynamic>{
      if (type != null) 'type': type,
      if (payloadId != null) 'payloadId': payloadId,
      if (transferId != null) 'transferId': transferId,
      if (fileName != null) 'fileName': fileName,
      if (relativePath != null) 'relativePath': relativePath,
      if (size != null) 'size': size,
      if (sha256 != null) 'sha256': sha256,
      if (status != null) 'status': status,
      if (reason != null) 'reason': reason,
    };
  }
}
