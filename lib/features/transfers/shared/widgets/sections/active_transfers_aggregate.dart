import 'package:zap/shared/models/active_transfer.dart';
import 'package:zap/shared/models/transfer_ui_phase.dart';

/// Overall progress and sizes across several transfer rows.
class TransferAggregate {
  const TransferAggregate({
    required this.progress,
    required this.transferredBytes,
    required this.totalBytes,
  });

  /// 0..1, weighted by file size when every row knows its size, so a
  /// finished 1 KB file next to an untouched 4 GB file reads ~0%, not 50%.
  final double progress;

  /// Bytes moved and expected, or null when any row's size is unknown.
  final int? transferredBytes;
  final int? totalBytes;

  static TransferAggregate of(Iterable<ActiveTransfer> rows) {
    final list = rows.toList(growable: false);
    if (list.isEmpty) {
      return const TransferAggregate(
          progress: 0, transferredBytes: null, totalBytes: null);
    }
    final sized = list.every((row) => (row.totalBytes ?? 0) > 0);
    if (!sized) {
      final average = list.fold<double>(
              0, (sum, row) => sum + row.progress.clamp(0.0, 1.0)) /
          list.length;
      return TransferAggregate(
          progress: average, transferredBytes: null, totalBytes: null);
    }
    var total = 0;
    var moved = 0;
    for (final row in list) {
      final size = row.totalBytes!;
      final done = row.phase == TransferUiPhase.completed
          ? size
          : row.transferredBytes ??
              (row.progress.clamp(0.0, 1.0) * size).round();
      total += size;
      moved += done.clamp(0, size);
    }
    return TransferAggregate(
      progress: total == 0 ? 0 : moved / total,
      transferredBytes: moved,
      totalBytes: total,
    );
  }
}
