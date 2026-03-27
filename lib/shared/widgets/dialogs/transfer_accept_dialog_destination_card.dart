import 'package:flutter/material.dart';

import 'package:unishare_app/features/transfers/shared/services/transfer/receive/receive_preferences_service.dart';
import 'package:unishare_app/shared/utils/file_size_formatter.dart';

class TransferAcceptDestinationCard extends StatelessWidget {
  const TransferAcceptDestinationCard({
    super.key,
    required this.destinationDirectory,
    required this.availableBytes,
    required this.canChooseDirectory,
    required this.isPickingDirectory,
    required this.duplicatePolicy,
    required this.onPickDirectory,
    required this.onSelectPolicy,
  });

  final String destinationDirectory;
  final int? availableBytes;
  final bool canChooseDirectory;
  final bool isPickingDirectory;
  final DuplicateNamePolicy duplicatePolicy;
  final VoidCallback onPickDirectory;
  final ValueChanged<DuplicateNamePolicy> onSelectPolicy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.82)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Save to',
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.folder_outlined),
            title: Text(
              destinationDirectory,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: availableBytes == null
                ? null
                : Text(
                    'Free space: ${FileSizeFormatter.format(availableBytes!)}',
                  ),
            trailing: canChooseDirectory
                ? TextButton(
                    onPressed: onPickDirectory,
                    child: Text(isPickingDirectory ? 'Choosing...' : 'Change'),
                  )
                : const Text('Downloads'),
          ),
          const SizedBox(height: 8),
          Text(
            'If a file already exists',
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: DuplicateNamePolicy.values.map((policy) {
              return ChoiceChip(
                label: Text(policy.label),
                selected: duplicatePolicy == policy,
                onSelected: (_) => onSelectPolicy(policy),
              );
            }).toList(growable: false),
          ),
        ],
      ),
    );
  }
}
