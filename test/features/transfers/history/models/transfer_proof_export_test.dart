import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/history/models/transfer_proof_export.dart';
import 'package:zap/features/transfers/shared/services/transfer/history/transfer_history_metadata_service.dart';
import 'package:zap/shared/database/database.dart';

void main() {
  test('a shared proof does not reveal where files are on this device', () {
    const path = '/home/asha/Private/plan.pdf';
    final export = TransferProofExportV1(
      generatedAt: DateTime(2026),
      entries: [
        TransferHistoryTableData(
          id: 'h1',
          fileName: 'plan.pdf',
          fileSize: 10,
          userOrDeviceName: 'Pixel',
          isSender: false,
          timestamp: DateTime(2026),
          status: 'completed',
          filePath: path,
        ),
      ],
      metadata: const TransferHistoryMetadata(
        historyId: 'h1',
        savedPath: path,
        sourcePath: path,
      ),
    );
    final decoded = jsonDecode(export.toJsonString()) as Map<String, dynamic>;
    final keys = <String>[];
    final values = <Object?>[];
    void walk(Object? node) {
      if (node is Map) {
        for (final entry in node.entries) {
          keys.add('${entry.key}');
          walk(entry.value);
        }
      } else if (node is List) {
        node.forEach(walk);
      } else {
        values.add(node);
      }
    }

    walk(decoded);
    expect(values, contains('plan.pdf'));
    expect(keys.where((key) => key.toLowerCase().contains('path')), isEmpty);
    expect(values.whereType<String>().where((v) => v.contains('/')), isEmpty);
  });
}
