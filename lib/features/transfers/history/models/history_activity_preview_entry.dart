import 'package:zap/l10n/app_copy.dart';
import 'package:zap/features/transfers/shared/services/transfer/history/transfer_history_metadata_service.dart';
import 'package:zap/shared/database/database.dart';

class HistoryActivityPreviewEntry {
  const HistoryActivityPreviewEntry({
    required this.items,
    this.metadata,
  });

  final List<TransferHistoryTableData> items;
  final TransferHistoryMetadata? metadata;

  bool get isBatch => items.length > 1;

  TransferHistoryTableData get primaryItem => items.first;

  String get title => isBatch
      ? AppCopy.text('ui9a89f696', [(items.length).toString()])
      : primaryItem.fileName;

  String get peerLabel =>
      metadata?.receiverLabel ??
      metadata?.senderLabel ??
      primaryItem.userOrDeviceName;

  int get totalBytes => items.fold<int>(0, (sum, item) => sum + item.fileSize);

  DateTime get timestamp => metadata?.completedAt ?? items.first.timestamp;
}
