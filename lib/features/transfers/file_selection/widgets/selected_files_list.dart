import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/app/theme/app_theme.dart';
import 'package:unishare_app/shared/utils/file_size_formatter.dart';
import 'package:unishare_app/shared/widgets/feedback/empty_state_widget.dart';
import 'package:unishare_app/shared/widgets/surfaces/app_card.dart';
import 'package:unishare_app/features/transfers/remote_share/controllers/remote_share_controller.dart';
import 'package:unishare_app/features/transfers/file_selection/widgets/file_selection_composer_summary.dart';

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
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          itemCount: files.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final file = files[index];
            final isInvalid = isInvalidSelectionFile(file);
            final sizeLabel = FileSizeFormatter.format(file.size);
            return AppCard(
              borderRadius: 20,
              color: isInvalid
                  ? Theme.of(context)
                      .colorScheme
                      .errorContainer
                      .withValues(alpha: 0.28)
                  : null,
              child: ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: isInvalid
                        ? Theme.of(context)
                            .colorScheme
                            .error
                            .withValues(alpha: 0.1)
                        : AppTheme.primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    isInvalid
                        ? Icons.warning_rounded
                        : Icons.insert_drive_file_rounded,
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
                    color:
                        isInvalid ? Theme.of(context).colorScheme.error : null,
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
                    color:
                        isInvalid ? Theme.of(context).colorScheme.error : null,
                  ),
                ),
                trailing: IconButton(
                  tooltip: 'Remove from batch',
                  icon: Icon(
                    Icons.close_rounded,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.48),
                  ),
                  onPressed: () => controller.removeSelectedFile(file),
                ),
              ),
            );
          },
        );
      }),
    );
  }
}
