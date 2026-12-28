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

  /// Shared with other people, so it leaves out where the files are on this
  /// device: paths carry the user's account and folder names.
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
              })
          .toList(growable: false),
    };
  }

  String toJsonString() => const JsonEncoder.withIndent('  ').convert(toJson());
}
