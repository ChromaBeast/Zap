part of 'selected_files_list.dart';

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
