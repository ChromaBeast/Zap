import 'dart:convert';

import 'package:zap/features/transfers/shared/services/transfer/history/transfer_history_metadata_service.dart';
import 'package:zap/shared/database/database.dart';

class TransferProofExportV1 {
  const TransferProofExportV1({
    required this.generatedAt,
    required this.entries,
    this.metadata,
  });

  final DateTime generatedAt;
  final List<TransferHistoryTableData> entries;
  final TransferHistoryMetadata? metadata;

  Map<String, dynamic> toJson() {
    return {
      'version': 1,
      'generatedAt': generatedAt.toIso8601String(),
      'metadata': metadata == null
          ? null
          : {
              'batchId': metadata!.batchId,
              'routeLabel': metadata!.routeLabel,
              'senderLabel': metadata!.senderLabel,
              'receiverLabel': metadata!.receiverLabel,
              'savedPath': metadata!.savedPath,
            },
      'entries': entries
          .map((entry) => {
                'id': entry.id,
                'fileName': entry.fileName,
                'fileSize': entry.fileSize,
                'status': entry.status,
                'timestamp': entry.timestamp.toIso8601String(),
                'isSender': entry.isSender,
                'peer': entry.userOrDeviceName,
                'path': entry.filePath,
              })
          .toList(growable: false),
    };
  }

  String toJsonString() => const JsonEncoder.withIndent('  ').convert(toJson());
}
