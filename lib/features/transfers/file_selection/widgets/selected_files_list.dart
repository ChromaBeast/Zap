import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zap/app/theme/app_theme.dart';
import 'package:zap/features/transfers/file_selection/models/selection_models.dart';
import 'package:zap/features/transfers/file_selection/widgets/file_selection_composer_summary.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_controller.dart';
import 'package:zap/shared/models/shareable_file.dart';
import 'package:zap/shared/utils/file_size_formatter.dart';
import 'package:zap/shared/widgets/feedback/empty_state_widget.dart';
import 'package:zap/shared/widgets/surfaces/app_card.dart';

class SelectedFilesList extends StatelessWidget {
  final RemoteShareController controller;

  const SelectedFilesList({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Obx(() {
        final files = controller.selectedFiles;
        if (files.isEmpty) {
          return const EmptyStateWidget(
            title: 'No files selected',
            message:
                'Add files or a folder to build a transfer, then choose a nearby device or friend.',
            icon: Icons.file_present_outlined,
          );
        }

        final dateAddedOrder = <String, int>{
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

        final children = <Widget>[
          _SelectionControls(controller: controller),
        ];

        final showGroupHeader =
            controller.selectionGroupMode.value != SelectionGroupMode.none;
        for (final group in groupedFiles) {
          if (showGroupHeader) {
            children.add(
              Padding(
                padding: const EdgeInsets.only(top: 4, bottom: 2),
                child: Text(
                  '${group.label} (${group.files.length})',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.78),
                      ),
                ),
              ),
            );
          }
          for (final file in group.files) {
            children.add(_FileRow(
              file: file,
              onPreview: () => _openPreview(context, file),
              onRemove: () => controller.removeSelectedFile(file),
            ));
          }
        }

        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          itemCount: children.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (_, index) => children[index],
        );
      }),
    );
  }

  Future<void> _openPreview(BuildContext context, ShareableFile file) async {
    await showDialog<void>(
      context: context,
      builder: (_) => _FilePreviewDialog(file: file),
    );
  }
}

class _SelectionControls extends StatelessWidget {
  const _SelectionControls({required this.controller});

  final RemoteShareController controller;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        ChoiceChip(
          label: const Text('Sort: Name'),
          selected:
              controller.selectionSortMode.value == SelectionSortMode.name,
          onSelected: (_) =>
              controller.selectionSortMode.value = SelectionSortMode.name,
        ),
        ChoiceChip(
          label: const Text('Sort: Size'),
          selected:
              controller.selectionSortMode.value == SelectionSortMode.size,
          onSelected: (_) =>
              controller.selectionSortMode.value = SelectionSortMode.size,
        ),
        ChoiceChip(
          label: const Text('Sort: Type'),
          selected:
              controller.selectionSortMode.value == SelectionSortMode.type,
          onSelected: (_) =>
              controller.selectionSortMode.value = SelectionSortMode.type,
        ),
        ChoiceChip(
          label: const Text('Sort: Date Added'),
          selected:
              controller.selectionSortMode.value == SelectionSortMode.dateAdded,
          onSelected: (_) =>
              controller.selectionSortMode.value = SelectionSortMode.dateAdded,
        ),
        ChoiceChip(
          label: const Text('Group: None'),
          selected:
              controller.selectionGroupMode.value == SelectionGroupMode.none,
          onSelected: (_) =>
              controller.selectionGroupMode.value = SelectionGroupMode.none,
        ),
        ChoiceChip(
          label: const Text('Group: Type'),
          selected:
              controller.selectionGroupMode.value == SelectionGroupMode.type,
          onSelected: (_) =>
              controller.selectionGroupMode.value = SelectionGroupMode.type,
        ),
        ChoiceChip(
          label: const Text('Group: Path'),
          selected:
              controller.selectionGroupMode.value == SelectionGroupMode.path,
          onSelected: (_) =>
              controller.selectionGroupMode.value = SelectionGroupMode.path,
        ),
      ],
    );
  }
}

class _FileRow extends StatelessWidget {
  const _FileRow({
    required this.file,
    required this.onPreview,
    required this.onRemove,
  });

  final ShareableFile file;
  final VoidCallback onPreview;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final isInvalid = isInvalidSelectionFile(file);
    final sizeLabel = FileSizeFormatter.format(file.size);

    return AppCard(
      borderRadius: 20,
      color: isInvalid
          ? Theme.of(context).colorScheme.errorContainer.withValues(alpha: 0.28)
          : null,
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: isInvalid
                ? Theme.of(context).colorScheme.error.withValues(alpha: 0.1)
                : AppTheme.primaryColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.center,
          child: Icon(
            isInvalid ? Icons.warning_rounded : Icons.insert_drive_file_rounded,
            color: isInvalid
                ? Theme.of(context).colorScheme.error
                : AppTheme.primaryColor,
          ),
        ),
        title: Text(
          file.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: isInvalid ? Theme.of(context).colorScheme.error : null,
          ),
        ),
        subtitle: Text(
          isInvalid
              ? '${file.cameFromDirectory ? file.displayPath : file.name}\nInvalid file. Remove it or replace it.'
              : file.cameFromDirectory
                  ? '${file.displayPath}\n$sizeLabel'
                  : sizeLabel,
          maxLines: isInvalid || file.cameFromDirectory ? 2 : 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: isInvalid ? Theme.of(context).colorScheme.error : null,
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: 'Preview',
              icon: const Icon(Icons.preview_rounded),
              onPressed: onPreview,
            ),
            IconButton(
              tooltip: 'Remove from batch',
              icon: Icon(
                Icons.close_rounded,
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.48),
              ),
              onPressed: onRemove,
            ),
          ],
        ),
      ),
    );
  }
}

class _FilePreviewDialog extends StatelessWidget {
  const _FilePreviewDialog({required this.file});

  final ShareableFile file;

  @override
  Widget build(BuildContext context) {
    final ext =
        file.name.contains('.') ? file.name.split('.').last.toLowerCase() : '';
    final isImage = ['png', 'jpg', 'jpeg', 'gif', 'webp'].contains(ext);

    return AlertDialog(
      title: Text(file.name),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isImage && file.file.bytes != null)
            SizedBox(
              height: 220,
              child: Image.memory(
                file.file.bytes!,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => const _PreviewFallback(),
              ),
            )
          else
            const _PreviewFallback(),
          const SizedBox(height: 12),
          Text('Path: ${file.path ?? 'Unavailable'}'),
          const SizedBox(height: 6),
          Text('Size: ${FileSizeFormatter.format(file.size)}'),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close'),
        ),
      ],
    );
  }
}

class _PreviewFallback extends StatelessWidget {
  const _PreviewFallback();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Theme.of(context).cardColor,
      ),
      child: const Text('Preview unavailable. Metadata view only.'),
    );
  }
}
