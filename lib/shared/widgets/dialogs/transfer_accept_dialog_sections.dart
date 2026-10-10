import 'package:zap/l10n/app_copy.dart';
import 'package:flutter/material.dart';

import 'package:zap/features/transfers/shared/services/transfer/receive/receive_preferences_service.dart';
import 'package:zap/shared/utils/file_size_formatter.dart';
import 'package:zap/shared/widgets/dialogs/transfer_accept_dialog_destination_card.dart';
import 'package:zap/shared/widgets/dialogs/transfer_accept_dialog_file_grouping.dart';
import 'package:zap/shared/widgets/dialogs/transfer_accept_dialog_file_tile.dart';
import 'package:zap/shared/widgets/dialogs/transfer_accept_dialog_models.dart';
import 'package:zap/shared/widgets/dialogs/transfer_accept_dialog_summary_card.dart';
import 'package:zap/shared/widgets/dialogs/transfer_accept_folder_group.dart';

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
    required this.rememberSender,
    required this.onPickDirectory,
    required this.onSelectPolicy,
    required this.onToggleFile,
    required this.onToggleRememberSender,
    this.rememberSenderLabel,
    this.onToggleGroup,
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
  final bool rememberSender;
  final VoidCallback onPickDirectory;
  final ValueChanged<DuplicateNamePolicy> onSelectPolicy;
  final ValueChanged<TransferAcceptFileOption> onToggleFile;
  final ValueChanged<bool> onToggleRememberSender;
  final String? rememberSenderLabel;
  final ValueChanged<AcceptDialogFileGroup>? onToggleGroup;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final subtitleColor = theme.colorScheme.onSurface.withValues(alpha: 0.62);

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
            if (rememberSenderLabel != null &&
                rememberSenderLabel!.trim().isNotEmpty) ...[
              const SizedBox(height: 14),
              Material(
                color: Colors.transparent,
                child: CheckboxListTile.adaptive(
                  value: rememberSender,
                  onChanged: (value) => onToggleRememberSender(value ?? false),
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(
                      color: theme.dividerColor.withValues(alpha: 0.72),
                    ),
                  ),
                  title: Text(
                    rememberSenderLabel!,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  subtitle: Text(
                    AppCopy.text('uic6e4fcbf'),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: subtitleColor,
                    ),
                  ),
                ),
              ),
            ],
            if (fileOptions.isNotEmpty) ...[
              const SizedBox(height: 14),
              _FileListHeader(
                selectedCount: selectedFileIds.length,
                totalCount: fileOptions.length,
                subtitleColor: subtitleColor,
              ),
              const SizedBox(height: 10),
              _buildFileList(),
              const SizedBox(height: 6),
              Text(
                AppCopy.text('ui3f51462b',
                    [(FileSizeFormatter.format(selectedBytes)).toString()]),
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

  Widget _buildFileList() {
    final groups = buildAcceptDialogFileGroups(fileOptions);
    final hasFolders = groups.any((g) => g.isFolder);
    if (!hasFolders) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final file in fileOptions)
            TransferAcceptFileTile(
              file: file,
              selected: selectedFileIds.contains(file.id),
              onChanged: () => onToggleFile(file),
            ),
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final group in groups)
          if (group.isFolder)
            TransferAcceptFolderGroup(
              group: group,
              selectedFileIds: selectedFileIds,
              onToggleFile: onToggleFile,
              onToggleGroup: onToggleGroup ?? (_) {},
            )
          else
            for (final file in group.files)
              TransferAcceptFileTile(
                file: file,
                selected: selectedFileIds.contains(file.id),
                onChanged: () => onToggleFile(file),
              ),
      ],
    );
  }
}

class _FileListHeader extends StatelessWidget {
  const _FileListHeader({
    required this.selectedCount,
    required this.totalCount,
    required this.subtitleColor,
  });

  final int selectedCount;
  final int totalCount;
  final Color subtitleColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: Text(
            AppCopy.text('ui823681e8'),
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Text(
          AppCopy.text('uie7855fa0',
              [(selectedCount).toString(), (totalCount).toString()]),
          style: theme.textTheme.bodySmall?.copyWith(
            color: subtitleColor,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
