import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/features/transfers/history/controllers/history_feature_state.dart';
import 'package:zap/features/transfers/history/models/transfer_proof_export.dart';
import 'package:zap/features/transfers/shared/services/transfer/history/transfer_history_metadata_service.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/shared/utils/file_size_formatter.dart';
import 'package:zap/shared/services/system/history/history_presentation.dart';
import 'package:share_plus/share_plus.dart';
import 'package:zap/shared/widgets/feedback/app_toast.dart';

part 'transfer_proof_sheet_components.dart';

class TransferProofSheet extends StatelessWidget {
  const TransferProofSheet({
    super.key,
    required this.title,
    required this.entries,
    required this.metadata,
  });

  final String title;
  final List<TransferHistoryTableData> entries;
  final TransferHistoryMetadata? metadata;

  static void showForEntry(
    TransferHistoryTableData entry,
    HistoryFeatureState controller,
  ) {
    Zap.bottomSheet(
      TransferProofSheet(
        title: entry.fileName,
        entries: [entry],
        metadata: controller.metadataFor(entry),
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  static void showForBatch(
    String title,
    List<TransferHistoryTableData> entries,
    TransferHistoryMetadata? metadata,
  ) {
    Zap.bottomSheet(
      TransferProofSheet(
        title: title,
        entries: entries,
        metadata: metadata,
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Zap.find<HistoryFeatureState>();
    final totalBytes =
        entries.fold<int>(0, (sum, entry) => sum + entry.fileSize);
    final batchMode = entries.length > 1;
    final effectiveMetadata = metadata ??
        (entries.isEmpty ? null : controller.metadataFor(entries.first));
    final proof = effectiveMetadata?.proof;
    final primaryEntry = entries.first;
    final duration = _proofDuration(effectiveMetadata, primaryEntry);

    return SafeArea(
      top: false,
      child: Container(
        constraints: BoxConstraints(maxHeight: Zap.height * 0.9),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: Theme.of(context).dividerColor,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Digital Receipt',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 6),
            Text(
              batchMode
                  ? '$title batch - ${entries.length} file(s) - ${FileSizeFormatter.format(totalBytes)}'
                  : '$title - ${FileSizeFormatter.format(totalBytes)}',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.66),
                  ),
            ),
            const SizedBox(height: 18),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _ProofBadge(
                  label: proof?.routeLabel ??
                      effectiveMetadata?.routeLabel ??
                      'Unknown route',
                ),
                _ProofBadge(
                  label:
                      proof?.encrypted == true ? 'Encrypted' : 'Not encrypted',
                ),
                _ProofBadge(
                  label: proof?.verificationState.label ?? 'Not verified',
                ),
              ],
            ),
            const SizedBox(height: 18),
            _ProofRow(
              label: 'Sender',
              value: proof?.senderLabel ??
                  effectiveMetadata?.senderLabel ??
                  'Unknown',
            ),
            _ProofRow(
              label: 'Receiver',
              value: proof?.receiverLabel ??
                  effectiveMetadata?.receiverLabel ??
                  'Unknown',
            ),
            _ProofRow(
              label: 'Saved path',
              value: proof?.savedPath ??
                  effectiveMetadata?.savedPath ??
                  entries.first.filePath ??
                  'Not available',
            ),
            _ProofRow(
              label: 'Completed',
              value: proof?.completedAt?.toLocal().toString() ??
                  primaryEntry.timestamp.toLocal().toString(),
            ),
            _ProofRow(
              label: 'Transfer ID',
              value: effectiveMetadata?.transferId ??
                  effectiveMetadata?.historyId ??
                  primaryEntry.id,
            ),
            _ProofRow(
              label: 'Checksum',
              value: proof?.verificationState.label ??
                  effectiveMetadata?.verificationState.label ??
                  'Not recorded',
            ),
            _ProofRow(
              label: 'Speed',
              value: duration == null
                  ? 'Not recorded'
                  : _proofSpeed(totalBytes, duration),
            ),
            _ProofRow(
              label: 'Duration',
              value: duration == null
                  ? 'Not recorded'
                  : _proofDurationLabel(duration),
            ),
            _ProofRow(
              label: 'Devices',
              value: _proofDevices(effectiveMetadata, primaryEntry),
            ),
            const SizedBox(height: 18),
            Text(
              batchMode ? 'Files in batch' : 'Transfer details',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.separated(
                itemCount: entries.length,
                separatorBuilder: (_, __) => const Divider(height: 18),
                itemBuilder: (context, index) {
                  final entry = entries[index];
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(entry.fileName),
                    subtitle: Text(
                      '${entry.isSender ? 'Sent' : 'Received'} - ${historyStatusPresentationForEntry(entry, metadata: controller.metadataFor(entry)).label}',
                    ),
                    trailing: Text(FileSizeFormatter.format(entry.fileSize)),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            _ProofActions(
              controller: controller,
              entries: entries,
              batchMode: batchMode,
              batchId: effectiveMetadata?.batchId,
              metadata: effectiveMetadata,
            ),
          ],
        ),
      ),
    );
  }
}

Duration? _proofDuration(
  TransferHistoryMetadata? metadata,
  TransferHistoryTableData entry,
) {
  final started = metadata?.startedAt;
  final completed = metadata?.completedAt ?? entry.timestamp;
  if (started == null || completed.isBefore(started)) return null;
  final duration = completed.difference(started);
  return duration.inMilliseconds <= 0 ? null : duration;
}

String _proofSpeed(int bytes, Duration duration) {
  final seconds = duration.inMilliseconds / 1000;
  if (seconds <= 0) return 'Not recorded';
  final bytesPerSecond = bytes / seconds;
  if (bytesPerSecond >= 1024 * 1024) {
    return '${(bytesPerSecond / (1024 * 1024)).toStringAsFixed(1)} MB/s';
  }
  if (bytesPerSecond >= 1024) {
    return '${(bytesPerSecond / 1024).toStringAsFixed(0)} KB/s';
  }
  return '${bytesPerSecond.toStringAsFixed(0)} B/s';
}

String _proofDurationLabel(Duration duration) {
  final minutes = duration.inMinutes;
  final seconds = duration.inSeconds % 60;
  if (minutes > 0) return '${minutes}m ${seconds}s';
  if (duration.inSeconds > 0) return '${duration.inSeconds}s';
  return '${duration.inMilliseconds}ms';
}

String _proofDevices(
  TransferHistoryMetadata? metadata,
  TransferHistoryTableData entry,
) {
  final source = metadata?.sourceDeviceId ?? metadata?.senderLabel;
  final target = metadata?.targetDeviceId ?? metadata?.receiverLabel;
  if ((source ?? '').isNotEmpty && (target ?? '').isNotEmpty) {
    return '$source -> $target';
  }
  return entry.userOrDeviceName;
}
