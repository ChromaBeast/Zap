import 'package:zap/l10n/app_copy.dart';
import 'dart:io' show File;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:zap/shared/models/shareable_file.dart';

enum TransferRecoveryKind {
  friendShare,
  remoteFriend,
  remoteDirect,
  offlineNearby,
}

class TransferRecoveryFile {
  const TransferRecoveryFile({
    required this.transferId,
    required this.fileName,
    required this.fileSize,
    required this.filePath,
    this.relativePath,
    this.sourceRoot,
    this.contentKind = ShareContentKind.file,
  });

  final String transferId;
  final String fileName;
  final int fileSize;
  final String filePath;
  final String? relativePath;
  final String? sourceRoot;
  final ShareContentKind contentKind;

  bool get existsSync =>
      !kIsWeb && filePath != '__content_uri__' && File(filePath).existsSync();

  ShareableFile toShareableFile() {
    return ShareableFile(
      name: fileName,
      size: fileSize,
      path: filePath == '__content_uri__' ? null : filePath,
      relativePath: relativePath ?? fileName,
      sourceRoot: sourceRoot,
      contentKind: contentKind,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'transferId': transferId,
      'fileName': fileName,
      'fileSize': fileSize,
      'filePath': filePath,
      if (relativePath != null) 'relativePath': relativePath,
      if (sourceRoot != null) 'sourceRoot': sourceRoot,
      if (contentKind != ShareContentKind.file) 'contentKind': contentKind.name,
    };
  }

  factory TransferRecoveryFile.fromJson(Map<dynamic, dynamic> json) {
    return TransferRecoveryFile(
      transferId: json['transferId'] as String? ?? '',
      fileName: json['fileName'] as String? ?? 'Unknown file',
      fileSize: (json['fileSize'] as num?)?.toInt() ?? 0,
      filePath: json['filePath'] as String? ?? '',
      relativePath: json['relativePath'] as String?,
      sourceRoot: json['sourceRoot'] as String?,
      contentKind: parseShareContentKind(json['contentKind']),
    );
  }

  static TransferRecoveryFile fromShareableFile(
    ShareableFile file,
    String transferId,
  ) {
    return TransferRecoveryFile(
      transferId: transferId,
      fileName: file.name,
      fileSize: file.size,
      filePath: file.path ?? '__content_uri__',
      relativePath: file.normalizedRelativePath,
      sourceRoot: file.sourceRoot,
      contentKind: file.contentKind,
    );
  }
}

class TransferRecoveryJob {
  const TransferRecoveryJob({
    required this.jobId,
    required this.kind,
    required this.files,
    required this.updatedAt,
    this.status,
    this.detail,
    this.metadata = const {},
  });

  final String jobId;
  final TransferRecoveryKind kind;
  final List<TransferRecoveryFile> files;
  final DateTime updatedAt;
  final String? status;
  final String? detail;
  final Map<String, dynamic> metadata;

  bool get isEmpty => files.isEmpty;
  String? stringMeta(String key) => metadata[key] as String?;
  bool? boolMeta(String key) => metadata[key] as bool?;
  int? intMeta(String key) => (metadata[key] as num?)?.toInt();

  TransferRecoveryJob copyWith({
    List<TransferRecoveryFile>? files,
    DateTime? updatedAt,
    String? status,
    String? detail,
    Map<String, dynamic>? metadata,
  }) {
    return TransferRecoveryJob(
      jobId: jobId,
      kind: kind,
      files: files ?? this.files,
      updatedAt: updatedAt ?? this.updatedAt,
      status: status ?? this.status,
      detail: detail ?? this.detail,
      metadata: metadata ?? this.metadata,
    );
  }

  TransferRecoveryJob removeTransferIds(Set<String> transferIds) {
    return copyWith(
      files: files
          .where((file) => !transferIds.contains(file.transferId))
          .toList(growable: false),
      updatedAt: DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'jobId': jobId,
      'kind': kind.name,
      'files': files.map((file) => file.toJson()).toList(growable: false),
      'updatedAt': updatedAt.toIso8601String(),
      if (status != null) 'status': status,
      if (detail != null) 'detail': detail,
      'metadata': metadata,
    };
  }

  factory TransferRecoveryJob.fromJson(Map<dynamic, dynamic> json) {
    final filesJson = json['files'] as List? ?? const [];
    final kindName = json['kind'] as String?;
    return TransferRecoveryJob(
      jobId: json['jobId'] as String? ?? '',
      kind: TransferRecoveryKind.values.firstWhere(
        (item) => item.name == kindName,
        orElse: () => TransferRecoveryKind.friendShare,
      ),
      files: filesJson
          .whereType<Map>()
          .map(TransferRecoveryFile.fromJson)
          .where(
              (file) => file.transferId.isNotEmpty && file.filePath.isNotEmpty)
          .toList(growable: false),
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ??
          DateTime.now(),
      status: json['status'] as String?,
      detail: json[AppCopy.text('ui60345894')] as String?,
      metadata: Map<String, dynamic>.from(
        (json['metadata'] as Map?) ?? const <String, dynamic>{},
      ),
    );
  }
}
