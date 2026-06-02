import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/core/widgets/zap_chip.dart';
import 'package:zap/core/theme/app_spacing.dart';

class CategoryChipsRow extends StatelessWidget {
  final RemoteShareWorkflow controller;

  const CategoryChipsRow({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      child: Row(
        children: [
          ZapChip(
            label: 'Images',
            icon: LucideIcons.image,
            onTap: () => controller.pickFiles(type: FileType.image),
          ),
          const SizedBox(width: AppSpacing.sm),
          ZapChip(
            label: 'Videos',
            icon: LucideIcons.video,
            onTap: () => controller.pickFiles(type: FileType.video),
          ),
          const SizedBox(width: AppSpacing.sm),
          ZapChip(
            label: 'Audio',
            icon: LucideIcons.music,
            onTap: () => controller.pickFiles(type: FileType.audio),
          ),
          const SizedBox(width: AppSpacing.sm),
          ZapChip(
            label: 'Docs',
            icon: LucideIcons.fileText,
            onTap: () => controller.pickFiles(
              type: FileType.custom,
              allowedExtensions: ['pdf', 'doc', 'docx', 'xls', 'xlsx', 'txt'],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          ZapChip(
            label: 'Folders',
            icon: LucideIcons.folder,
            onTap: controller.pickFolder,
          ),
        ],
      ),
    );
  }
}
