import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/core/widgets/app_chip.dart';
import 'package:zap/core/theme/app_tokens.dart';

class CategoryChipsRow extends StatelessWidget {
  final RemoteShareWorkflow controller;

  const CategoryChipsRow({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(
        horizontal: AppTokens.space16,
        vertical: AppTokens.space8,
      ),
      child: Row(
        children: [
          AppChip(
            label: 'Images',
            icon: LucideIcons.image,
            onTap: () => controller.pickFiles(type: FileType.image),
          ),
          const SizedBox(width: AppTokens.space8),
          AppChip(
            label: 'Videos',
            icon: LucideIcons.video,
            onTap: () => controller.pickFiles(type: FileType.video),
          ),
          const SizedBox(width: AppTokens.space8),
          AppChip(
            label: 'Audio',
            icon: LucideIcons.music,
            onTap: () => controller.pickFiles(type: FileType.audio),
          ),
          const SizedBox(width: AppTokens.space8),
          AppChip(
            label: 'Docs',
            icon: LucideIcons.file_text,
            onTap: () => controller.pickFiles(
              type: FileType.custom,
              allowedExtensions: ['pdf', 'doc', 'docx', 'xls', 'xlsx', 'txt'],
            ),
          ),
          const SizedBox(width: AppTokens.space8),
          AppChip(
            label: 'Folders',
            icon: LucideIcons.folder,
            onTap: controller.pickFolder,
          ),
        ],
      ),
    );
  }
}
