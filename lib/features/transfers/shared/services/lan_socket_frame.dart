/// Strongly typed socket frame for LAN direct transport communication.
class LanSocketFrame {
  final String? type;
  final String? action;
  final String? status;
  final String? transferId;
  final String? fileName;
  final int? fileSize;
  final Map<String, dynamic> raw;

  const LanSocketFrame({
    this.type,
    this.action,
    this.status,
    this.transferId,
    this.fileName,
    this.fileSize,
    this.raw = const <String, dynamic>{},
  });

  factory LanSocketFrame.fromMap(Map<String, dynamic> map) {
    return LanSocketFrame(
      type: map['type']?.toString(),
      action: map['action']?.toString(),
      status: map['status']?.toString(),
      transferId: map['transferId']?.toString() ?? map['id']?.toString(),
      fileName: map['fileName']?.toString() ?? map['name']?.toString(),
      fileSize: map['fileSize'] is int
          ? map['fileSize'] as int
          : int.tryParse(map['fileSize']?.toString() ?? ''),
      raw: map,
    );
  }

  dynamic operator [](String key) => raw[key];

  Map<String, dynamic> toMap() {
    if (raw.isNotEmpty) return raw;
    final map = <String, dynamic>{};
    if (type != null) map['type'] = type;
    if (action != null) map['action'] = action;
    if (status != null) map['status'] = status;
    if (transferId != null) map['transferId'] = transferId;
    if (fileName != null) map['fileName'] = fileName;
    if (fileSize != null) map['fileSize'] = fileSize;
    return map;
  }
}
