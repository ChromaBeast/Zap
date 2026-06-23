import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/core/widgets/zap_chip.dart';
import 'package:zap/core/theme/zap_tokens.dart';

class CategoryChipsRow extends StatelessWidget {
  final RemoteShareWorkflow controller;

  const CategoryChipsRow({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(
        horizontal: ZapTokens.space16,
        vertical: ZapTokens.space8,
      ),
      child: Row(
        children: [
          ZapChip(
            label: 'Images',
            icon: LucideIcons.image,
            onTap: () => controller.pickFiles(type: FileType.image),
          ),
          const SizedBox(width: ZapTokens.space8),
          ZapChip(
            label: 'Videos',
            icon: LucideIcons.video,
            onTap: () => controller.pickFiles(type: FileType.video),
          ),
          const SizedBox(width: ZapTokens.space8),
          ZapChip(
            label: 'Audio',
            icon: LucideIcons.music,
            onTap: () => controller.pickFiles(type: FileType.audio),
          ),
          const SizedBox(width: ZapTokens.space8),
          ZapChip(
            label: 'Docs',
            icon: LucideIcons.file_text,
            onTap: () => controller.pickFiles(
              type: FileType.custom,
              allowedExtensions: ['pdf', 'doc', 'docx', 'xls', 'xlsx', 'txt'],
            ),
          ),
          const SizedBox(width: ZapTokens.space8),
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
