import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/core/widgets/zap_chip.dart';
import 'package:zap/core/widgets/zap_file_card.dart';
import 'package:zap/core/widgets/zap_empty_state.dart';
import 'package:zap/features/transfers/file_selection/models/selection_models.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/shared/models/shareable_file.dart';
import 'package:zap/shared/utils/file_size_formatter.dart';
import 'package:zap/core/theme/app_spacing.dart';

class SelectedFilesList extends StatelessWidget {
  const SelectedFilesList({super.key, required this.controller});

  final RemoteShareWorkflow controller;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: AppSignalBuilder(() {
        final files = controller.selectedFiles;
        if (files.isEmpty) {
          return const ZapEmptyState(
            iconData: LucideIcons.file,
            headline: 'No Files Selected',
            subtext: 'Add files or a folder to build a transfer batch.',
          );
        }

        final dateAddedOrder = {
          for (var i = 0; i < files.length; i++)
            shareableFileSelectionKey(files[i]): i,
        };
        final sortedFiles = sortSelectionFiles(
          files,
          mode: controller.selectionSortMode.value,
          dateAddedOrder: dateAddedOrder,
        );
        final groupedFiles = groupSelectionFiles(
          sortedFiles,
          mode: controller.selectionGroupMode.value,
        );

        final items = <Widget>[
          _SelectionControls(controller: controller),
        ];

        final showGroupHeader = controller.selectionGroupMode.value != SelectionGroupMode.none;
        for (final group in groupedFiles) {
          if (showGroupHeader) {
            items.add(
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                child: Text(
                  '${group.label} (${group.files.length})',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 14),
                ),
              ),
            );
          }
          for (final file in group.files) {
            final sizeLabel = FileSizeFormatter.format(file.size);
            items.add(
              GestureDetector(
                onTap: () => _openPreview(context, file),
                child: Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: ZapFileCard(
                    name: file.name,
                    size: sizeLabel,
                    onRemove: () => controller.removeSelectedFile(file),
                  ),
                ),
              ),
            );
          }
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          itemCount: items.length,
          itemBuilder: (_, index) => items[index],
        );
      }),
    );
  }

  void _openPreview(BuildContext context, ShareableFile file) {
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(file.name),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(LucideIcons.file, size: 48, color: Colors.blue),
            const SizedBox(height: AppSpacing.md),
            Text('Path: ${file.path ?? 'Unavailable'}'),
            const SizedBox(height: AppSpacing.sm),
            Text('Size: ${FileSizeFormatter.format(file.size)}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

class _SelectionControls extends StatelessWidget {
  const _SelectionControls({required this.controller});

  final RemoteShareWorkflow controller;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            ZapChip(
              label: 'Sort: Name',
              isSelected: controller.selectionSortMode.value == SelectionSortMode.name,
              onTap: () => controller.selectionSortMode.value = SelectionSortMode.name,
            ),
            const SizedBox(width: AppSpacing.xs),
            ZapChip(
              label: 'Sort: Size',
              isSelected: controller.selectionSortMode.value == SelectionSortMode.size,
              onTap: () => controller.selectionSortMode.value = SelectionSortMode.size,
            ),
            const SizedBox(width: AppSpacing.xs),
            ZapChip(
              label: 'Group: Type',
              isSelected: controller.selectionGroupMode.value == SelectionGroupMode.type,
              onTap: () => controller.selectionGroupMode.value = SelectionGroupMode.type,
            ),
            const SizedBox(width: AppSpacing.xs),
            ZapChip(
              label: 'Group: None',
              isSelected: controller.selectionGroupMode.value == SelectionGroupMode.none,
              onTap: () => controller.selectionGroupMode.value = SelectionGroupMode.none,
            ),
          ],
        ),
      ),
    );
  }
}
