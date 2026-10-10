part of 'receive_preferences_service.dart';

enum DuplicateNamePolicy {
  rename,
  replace,
  skip,
}

extension DuplicateNamePolicyX on DuplicateNamePolicy {
  String get label {
    switch (this) {
      case DuplicateNamePolicy.rename:
        return AppCopy.text('ui7a9b0017');
      case DuplicateNamePolicy.replace:
        return AppCopy.text('ui60d134c0');
      case DuplicateNamePolicy.skip:
        return AppCopy.text('ui75072687');
    }
  }

  String get storageValue => name;
}

class ReceiveFilePlan {
  const ReceiveFilePlan({
    required this.fileName,
    required this.size,
    this.transferId,
    this.relativePath,
    this.sha256,
  });

  final String fileName;
  final int size;
  final String? transferId;
  final String? relativePath;
  final String? sha256;

  Map<String, dynamic> toJson() {
    return {
      'fileName': fileName,
      'size': size,
      if (transferId != null) 'transferId': transferId,
      if (relativePath != null) 'relativePath': relativePath,
      if (sha256 != null) 'sha256': sha256,
    };
  }

  factory ReceiveFilePlan.fromJson(Map<dynamic, dynamic> json) {
    return ReceiveFilePlan(
      fileName: json['fileName'] as String? ?? 'Incoming file',
      size: json['size'] as int? ?? 0,
      transferId: json['transferId'] as String?,
      relativePath: json['relativePath'] as String?,
      sha256: json['sha256'] as String?,
    );
  }
}

class PendingReceivePlan {
  const PendingReceivePlan({
    required this.destinationDirectory,
    required this.duplicatePolicy,
    required this.files,
  });

  final String destinationDirectory;
  final DuplicateNamePolicy duplicatePolicy;
  final List<ReceiveFilePlan> files;

  ReceiveFilePlan? fileForTransfer(String? transferId) {
    if (transferId == null) return null;
    return files.firstWhereOrNull((file) => file.transferId == transferId);
  }

  PendingReceivePlan removeTransfer(String? transferId) {
    if (transferId == null) return this;
    return PendingReceivePlan(
      destinationDirectory: destinationDirectory,
      duplicatePolicy: duplicatePolicy,
      files: files.where((file) => file.transferId != transferId).toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'destinationDirectory': destinationDirectory,
      'duplicatePolicy': duplicatePolicy.storageValue,
      'files': files.map((file) => file.toJson()).toList(growable: false),
    };
  }

  factory PendingReceivePlan.fromJson(Map<dynamic, dynamic> json) {
    final duplicatePolicyValue = json['duplicatePolicy'] as String?;
    final filesJson = json['files'] as List? ?? const [];
    return PendingReceivePlan(
      destinationDirectory: json['destinationDirectory'] as String? ?? '',
      duplicatePolicy: DuplicateNamePolicy.values.firstWhereOrNull(
            (policy) => policy.storageValue == duplicatePolicyValue,
          ) ??
          DuplicateNamePolicy.rename,
      files: filesJson
          .whereType<Map>()
          .map(ReceiveFilePlan.fromJson)
          .toList(growable: false),
    );
  }
}
