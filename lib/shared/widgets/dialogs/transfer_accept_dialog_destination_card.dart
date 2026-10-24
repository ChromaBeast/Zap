import 'package:zap/l10n/app_copy.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/transfers/shared/services/transfer/receive/receive_preferences_service.dart';
import 'package:zap/shared/utils/file_size_formatter.dart';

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
            AppCopy.text('uif1c67ab1'),
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          AppListTile(
            leading: const Icon(Icons.folder_outlined),
            title: kIsWeb ? 'Browser Downloads' : destinationDirectory,
            subtitle: kIsWeb
                ? 'Your browser chooses where to save files and handles duplicate names.'
                : availableBytes == null
                    ? null
                    : AppCopy.text('uia8ce5bdf', [
                        (FileSizeFormatter.format(availableBytes!)).toString()
                      ]),
            trailing: !kIsWeb && canChooseDirectory
                ? AppButton(
                    onTap: onPickDirectory,
                    label: isPickingDirectory
                        ? AppCopy.text('ui254f60a5')
                        : AppCopy.text('uia1de2fdd'),
                    size: AppButtonSize.small,
                    variant: AppButtonVariant.secondary,
                  )
                : kIsWeb
                    ? null
                    : Text(AppCopy.text('ui539307de')),
          ),
          if (!kIsWeb) ...[
            const SizedBox(height: 8),
            Text(
              AppCopy.text('uief87c8fb'),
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
        ],
      ),
    );
  }
}
