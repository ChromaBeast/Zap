import 'package:flutter/material.dart';

import 'package:unishare_app/shared/utils/file_size_formatter.dart';
import 'package:unishare_app/shared/widgets/dialogs/transfer_accept_dialog_models.dart';

class TransferAcceptFileTile extends StatelessWidget {
  const TransferAcceptFileTile({
    super.key,
    required this.file,
    required this.selected,
    required this.onChanged,
  });

  final TransferAcceptFileOption file;
  final bool selected;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final secondaryText = file.relativePath?.isNotEmpty == true
        ? '${file.relativePath} | ${FileSizeFormatter.format(file.size)}'
        : FileSizeFormatter.format(file.size);

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.82)),
      ),
      child: Row(
        children: [
          Checkbox(value: selected, onChanged: (_) => onChanged()),
          Icon(
            Icons.insert_drive_file_outlined,
            size: 18,
            color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  file.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  secondaryText,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
