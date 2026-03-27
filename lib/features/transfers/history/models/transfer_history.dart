class TransferHistory {
  final String id;
  final String fileName;
  final int fileSize;
  final String userOrDeviceName;
  final bool isSender;
  final DateTime timestamp;
  final String status;
  final String? filePath;

  TransferHistory({
    required this.id,
    required this.fileName,
    required this.fileSize,
    required this.userOrDeviceName,
    required this.isSender,
    required this.timestamp,
    required this.status,
    this.filePath,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'fileName': fileName,
      'fileSize': fileSize,
      'userOrDeviceName': userOrDeviceName,
      'isSender': isSender,
      'timestamp': timestamp.toIso8601String(),
      'status': status,
      'filePath': filePath,
    };
  }

  factory TransferHistory.fromMap(Map<String, dynamic> map) {
    return TransferHistory(
      id: map['id'],
      fileName: map['fileName'],
      fileSize: map['fileSize'],
      userOrDeviceName: map['userOrDeviceName'],
      isSender: map['isSender'],
      timestamp: DateTime.parse(map['timestamp']),
      status: map['status'],
      filePath: map['filePath'],
    );
  }
}
