import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/features/transfers/history/controllers/history_feature_state.dart';
import 'package:zap/features/transfers/history/models/transfer_proof_export.dart';
import 'package:zap/features/transfers/shared/services/transfer/history/transfer_history_metadata_service.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/shared/utils/file_size_formatter.dart';
import 'package:zap/shared/services/system/history/history_presentation.dart';
import 'package:share_plus/share_plus.dart';
import 'package:zap/shared/widgets/feedback/app_toast.dart';
import 'package:zap/shared/widgets/surfaces/bottom_sheet_drag_handle.dart';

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

    final currentUserDisplayName = FirebaseAuth.instance.currentUser?.displayName ??
        FirebaseAuth.instance.currentUser?.email?.split('@').first ??
        'You';

    final String senderName;
    final String receiverName;

    if (primaryEntry.isSender) {
      senderName = proof?.senderLabel ??
          effectiveMetadata?.senderLabel ??
          currentUserDisplayName;
      receiverName = proof?.receiverLabel ??
          effectiveMetadata?.receiverLabel ??
          primaryEntry.userOrDeviceName;
    } else {
      senderName = proof?.senderLabel ??
          effectiveMetadata?.senderLabel ??
          primaryEntry.userOrDeviceName;
      receiverName = proof?.receiverLabel ??
          effectiveMetadata?.receiverLabel ??
          currentUserDisplayName;
    }

    final theme = Theme.of(context);

    return SafeArea(
      top: false,
      child: Container(
        constraints: BoxConstraints(maxHeight: Zap.height * 0.85),
        decoration: BoxDecoration(
          color: theme.scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const BottomSheetDragHandle(),
            Text(
              'Digital Receipt',
              style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 14),
            Flexible(
              child: Container(
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: theme.dividerColor.withValues(alpha: 0.8),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 16,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Column(
                            children: [
                              Container(
                                width: 72,
                                height: 72,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: const Color(0xFF2EAD62).withValues(alpha: 0.12),
                                ),
                                child: const Icon(
                                  Icons.check_circle_rounded,
                                  color: Color(0xFF2EAD62),
                                  size: 48,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                FileSizeFormatter.format(totalBytes),
                                style: theme.textTheme.headlineMedium?.copyWith(
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: -0.5,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF2EAD62),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Transfer Successful',
                                    style: theme.textTheme.labelLarge?.copyWith(
                                      color: const Color(0xFF2EAD62),
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        const DashedDivider(),
                        const SizedBox(height: 16),
                        _ReceiptInfoRow(
                          label: 'Sender',
                          value: senderName,
                        ),
                        _ReceiptInfoRow(
                          label: 'Receiver',
                          value: receiverName,
                        ),
                        _ReceiptInfoRow(
                          label: 'Saved Path',
                          value: proof?.savedPath ??
                              effectiveMetadata?.savedPath ??
                              entries.first.filePath ??
                              'Not available',
                        ),
                        _ReceiptInfoRow(
                          label: 'Completed',
                          value: proof?.completedAt?.toLocal().toString() ??
                              primaryEntry.timestamp.toLocal().toString(),
                        ),
                        if (duration != null)
                          _ReceiptInfoRow(
                            label: 'Speed & Duration',
                            value: '${_proofSpeed(totalBytes, duration)} (in ${_proofDurationLabel(duration)})',
                          ),
                        const SizedBox(height: 16),
                        const DashedDivider(),
                        const SizedBox(height: 16),
                        Text(
                          batchMode ? 'Files in batch' : 'Transfer details',
                          style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        const SizedBox(height: 8),
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          padding: EdgeInsets.zero,
                          itemCount: entries.length,
                          separatorBuilder: (_, __) => const Divider(height: 12),
                          itemBuilder: (context, index) {
                            final entry = entries[index];
                            return ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(
                                entry.fileName,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: Text(
                                '${entry.isSender ? 'Sent' : 'Received'} - ${historyStatusPresentationForEntry(entry, metadata: controller.metadataFor(entry)).label}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                                ),
                              ),
                              trailing: Text(
                                FileSizeFormatter.format(entry.fileSize),
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: theme.colorScheme.onSurface.withValues(alpha: 0.8),
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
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

