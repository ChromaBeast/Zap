import 'package:flutter/material.dart';

import 'package:unishare_app/core/services/sharing/transfer/receive/receive_preferences_service.dart';
import 'package:unishare_app/core/utils/file_size_formatter.dart';
import 'package:unishare_app/core/widgets/dialogs/transfer_accept_dialog_destination_card.dart';
import 'package:unishare_app/core/widgets/dialogs/transfer_accept_dialog_file_tile.dart';
import 'package:unishare_app/core/widgets/dialogs/transfer_accept_dialog_models.dart';
import 'package:unishare_app/core/widgets/dialogs/transfer_accept_dialog_summary_card.dart';

class TransferAcceptContent extends StatelessWidget {
  const TransferAcceptContent({
    super.key,
    required this.titleText,
    required this.senderLabel,
    required this.summaryName,
    required this.sizeLabel,
    required this.destinationDirectory,
    required this.availableBytes,
    required this.canChooseDirectory,
    required this.isPickingDirectory,
    required this.duplicatePolicy,
    required this.fileOptions,
    required this.selectedFileIds,
    required this.selectedBytes,
    required this.onPickDirectory,
    required this.onSelectPolicy,
    required this.onToggleFile,
  });

  final String titleText;
  final String senderLabel;
  final String summaryName;
  final String sizeLabel;
  final String destinationDirectory;
  final int? availableBytes;
  final bool canChooseDirectory;
  final bool isPickingDirectory;
  final DuplicateNamePolicy duplicatePolicy;
  final List<TransferAcceptFileOption> fileOptions;
  final Set<String> selectedFileIds;
  final int selectedBytes;
  final VoidCallback onPickDirectory;
  final ValueChanged<DuplicateNamePolicy> onSelectPolicy;
  final ValueChanged<TransferAcceptFileOption> onToggleFile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final subtitleColor =
        theme.colorScheme.onSurface.withValues(alpha: 0.62);

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 520),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TransferAcceptSummaryCard(
              senderLabel: senderLabel,
              summaryName: summaryName,
              sizeLabel: sizeLabel,
            ),
            const SizedBox(height: 14),
            TransferAcceptDestinationCard(
              destinationDirectory: destinationDirectory,
              availableBytes: availableBytes,
              canChooseDirectory: canChooseDirectory,
              isPickingDirectory: isPickingDirectory,
              duplicatePolicy: duplicatePolicy,
              onPickDirectory: onPickDirectory,
              onSelectPolicy: onSelectPolicy,
            ),
            if (fileOptions.isNotEmpty) ...[
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Files to receive',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Text(
                    '${selectedFileIds.length}/${fileOptions.length} selected',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: subtitleColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              for (final file in fileOptions)
                TransferAcceptFileTile(
                  file: file,
                  selected: selectedFileIds.contains(file.id),
                  onChanged: () => onToggleFile(file),
                ),
              const SizedBox(height: 6),
              Text(
                'Selected size: ${FileSizeFormatter.format(selectedBytes)}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: subtitleColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
