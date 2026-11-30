import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:file_picker/file_picker.dart';
import 'package:zap/shared/utils/capability_detector.dart';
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
            label: AppCopy.text('ui17ec53cb'),
            icon: LucideIcons.image,
            onTap: () => controller.pickFiles(type: FileType.image),
          ),
          const SizedBox(width: AppTokens.space8),
          AppChip(
            label: AppCopy.text('ui63609fed'),
            icon: LucideIcons.video,
            onTap: () => controller.pickFiles(type: FileType.video),
          ),
          const SizedBox(width: AppTokens.space8),
          AppChip(
            label: AppCopy.text('ui88971439'),
            icon: LucideIcons.eighth_notes,
            onTap: () => controller.pickFiles(type: FileType.audio),
          ),
          const SizedBox(width: AppTokens.space8),
          AppChip(
            label: AppCopy.text('ui8fcacbf2'),
            icon: LucideIcons.file_text,
            onTap: () => controller.pickFiles(
              type: FileType.custom,
              allowedExtensions: ['pdf', 'doc', 'docx', 'xls', 'xlsx', 'txt'],
            ),
          ),
          if (CapabilityDetector.hasDirectoryPickerSupport()) ...[
            const SizedBox(width: AppTokens.space8),
            AppChip(
              label: AppCopy.text('ui542fed8a'),
              icon: LucideIcons.folder,
              onTap: controller.pickFolder,
            ),
          ],
        ],
      ),
    );
  }
}
