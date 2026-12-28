import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';

import 'package:zap/features/transfers/shared/services/transfer/receive/auto_accept_guard.dart';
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
    this.notice,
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
  final Widget? notice;

  @override
  Widget build(BuildContext context) {
    final subtitleColor = AppTokens.mutedTextFor(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 520),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (notice != null) ...[
              notice!,
              const SizedBox(height: AppTokens.space20),
            ],
            TransferAcceptSummaryCard(
              senderLabel: senderLabel,
              summaryName: summaryName,
              sizeLabel: sizeLabel,
            ),
            _RiskyFilesWarning(fileOptions),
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
                style: AppTokens.bodyMd.copyWith(
                  fontSize: 12,
                  color: subtitleColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: AppTokens.space12),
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
              _RememberSenderTile(
                label: rememberSenderLabel!,
                value: rememberSender,
                onChanged: onToggleRememberSender,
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

/// Lets later requests from this sender skip the prompt.
class _RememberSenderTile extends StatelessWidget {
  const _RememberSenderTile({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: CheckboxListTile.adaptive(
        value: value,
        onChanged: (value) => onChanged(value ?? false),
        controlAffinity: ListTileControlAffinity.leading,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        tileColor: AppTokens.cardFor(context),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.r16),
        ),
        title: Text(
          label,
          style: AppTokens.bodyMd.copyWith(
            fontWeight: FontWeight.w600,
            color: AppTokens.textFor(context),
          ),
        ),
        subtitle: Text(
          AppCopy.text('uic6e4fcbf'),
          style: AppTokens.bodyMd.copyWith(
            fontSize: 12,
            color: AppTokens.mutedTextFor(context),
          ),
        ),
      ),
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
    return Row(
      children: [
        Expanded(
          child: Text(
            AppCopy.text('ui823681e8').toUpperCase(),
            style: AppTokens.label.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: AppTokens.trackingCaps,
              color: subtitleColor,
            ),
          ),
        ),
        Text(
          AppCopy.text('uie7855fa0',
              [(selectedCount).toString(), (totalCount).toString()]),
          style: AppTokens.bodyMd.copyWith(
            fontSize: 12,
            color: AppTokens.accentFor(context),
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _RiskyFilesWarning extends StatelessWidget {
  const _RiskyFilesWarning(this.fileOptions);

  final List<TransferAcceptFileOption> fileOptions;

  @override
  Widget build(BuildContext context) {
    // A sender names the file and its path separately; either can carry the
    // extension it is saved under.
    final names = [
      for (final file in fileOptions) ...[file.name, file.relativePath ?? ''],
    ];
    if (!AutoAcceptGuard.hasRiskyFile(names)) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(top: AppTokens.space12),
      child: Text(
        AppCopy.text('uiRiskyFilesWarning'),
        key: const ValueKey('transfer_accept_risky_warning'),
        style: AppTokens.bodyMd.copyWith(
          fontSize: 13,
          color: AppTokens.warningStrong,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
