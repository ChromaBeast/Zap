import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/transfers/shared/services/transfer/receive/receive_preferences_service.dart';
import 'package:zap/shared/utils/file_size_formatter.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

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
    final labelStyle = AppTokens.label.copyWith(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      letterSpacing: AppTokens.trackingCaps,
      color: AppTokens.mutedTextFor(context),
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTokens.space12),
      decoration: BoxDecoration(
        color: AppTokens.cardFor(context),
        borderRadius: BorderRadius.circular(AppTokens.r16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppCopy.text('uif1c67ab1').toUpperCase(), style: labelStyle),
          const SizedBox(height: 8),
          AppListTile(
            leading: Icon(LucideIcons.folder_open,
                color: AppTokens.mutedTextFor(context)),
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
                    variant: AppButtonVariant.ghost,
                  )
                : kIsWeb
                    ? null
                    : Text(AppCopy.text('ui539307de')),
          ),
          if (!kIsWeb) ...[
            const SizedBox(height: 8),
            Text(AppCopy.text('uief87c8fb').toUpperCase(), style: labelStyle),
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
