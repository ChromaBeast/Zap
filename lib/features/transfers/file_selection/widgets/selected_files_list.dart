import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/app/theme/app_theme.dart';
import 'package:unishare_app/shared/utils/file_size_formatter.dart';
import 'package:unishare_app/shared/widgets/feedback/empty_state_widget.dart';
import 'package:unishare_app/shared/widgets/surfaces/app_card.dart';
import 'package:unishare_app/features/transfers/remote_share/controllers/remote_share_controller.dart';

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
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
          itemCount: files.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final file = files[index];
            return AppCard(
              borderRadius: 20,
              child: ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.insert_drive_file_rounded,
                    color: AppTheme.primaryColor,
                  ),
                ),
                title: Text(
                  file.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  file.cameFromDirectory
                      ? '${file.displayPath}\n${FileSizeFormatter.format(file.size)}'
                      : FileSizeFormatter.format(file.size),
                  maxLines: file.cameFromDirectory ? 2 : 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: IconButton(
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
