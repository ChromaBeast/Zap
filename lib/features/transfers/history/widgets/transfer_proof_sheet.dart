import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/shared/database/database.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer/history/transfer_history_metadata_service.dart';
import 'package:unishare_app/shared/utils/file_size_formatter.dart';
import 'package:unishare_app/features/transfers/history/controllers/history_controller.dart';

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
    HistoryController controller,
  ) {
    Get.bottomSheet(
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
    Get.bottomSheet(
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
    final controller = Get.find<HistoryController>();
    final totalBytes =
        entries.fold<int>(0, (sum, entry) => sum + entry.fileSize);
    final batchMode = entries.length > 1;
    final effectiveMetadata = metadata ??
        (entries.isEmpty ? null : controller.metadataFor(entries.first));

    return SafeArea(
      top: false,
      child: Container(
        constraints: BoxConstraints(maxHeight: Get.height * 0.9),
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
              batchMode ? '$title batch' : title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 6),
            Text(
              '${entries.length} file(s) â€¢ ${FileSizeFormatter.format(totalBytes)}',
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
                  label: effectiveMetadata?.routeLabel ?? 'Unknown route',
                ),
                _ProofBadge(
                  label: effectiveMetadata?.encrypted == true
                      ? 'Encrypted'
                      : 'Not encrypted',
                ),
                _ProofBadge(
                  label: switch (effectiveMetadata?.verificationState) {
                    TransferVerificationState.verified => 'Verified',
                    TransferVerificationState.failed => 'Verification failed',
                    TransferVerificationState.skipped => 'Verification skipped',
                    _ => 'Not verified',
                  },
                ),
              ],
            ),
            const SizedBox(height: 18),
            _ProofRow(
              label: 'Sender',
              value: effectiveMetadata?.senderLabel ?? 'Unknown',
            ),
            _ProofRow(
              label: 'Receiver',
              value: effectiveMetadata?.receiverLabel ?? 'Unknown',
            ),
            _ProofRow(
              label: 'Saved path',
              value: effectiveMetadata?.savedPath ??
                  entries.first.filePath ??
                  'Not available',
            ),
            _ProofRow(
              label: 'Completed',
              value: entries.first.timestamp.toLocal().toString(),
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
                      '${entry.isSender ? 'Sent' : 'Received'} â€¢ ${entry.status}',
                    ),
                    trailing: Text(FileSizeFormatter.format(entry.fileSize)),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                if (!batchMode)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => controller.revealEntry(entries.first),
                      child: const Text('Reveal'),
                    ),
                  ),
                if (!batchMode) const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    onPressed: () async {
                      if (batchMode) {
                        await controller
                            .resendBatch(effectiveMetadata?.batchId);
                      } else {
                        await controller.resendEntry(entries.first);
                      }
                    },
                    child: Text(batchMode ? 'Resend batch' : 'Resend'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
