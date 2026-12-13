import 'package:file_picker/file_picker.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_button.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/l10n/app_copy.dart';
import 'package:zap/shared/utils/capability_detector.dart';

/// The one Add files entry point on Select files: a menu of file types.
class AddFilesMenuButton extends StatelessWidget {
  const AddFilesMenuButton({super.key, required this.controller});

  final RemoteShareWorkflow controller;

  static const _docExtensions = ['pdf', 'doc', 'docx', 'xls', 'xlsx', 'txt'];

  List<(IconData, String, VoidCallback)> _entries() => [
        (
          LucideIcons.files,
          AppCopy.text('ui1ed50feb'),
          () => controller.pickFiles(type: FileType.any),
        ),
        (
          LucideIcons.image,
          AppCopy.text('ui17ec53cb'),
          () => controller.pickFiles(type: FileType.image),
        ),
        (
          LucideIcons.video,
          AppCopy.text('ui63609fed'),
          () => controller.pickFiles(type: FileType.video),
        ),
        (
          LucideIcons.eighth_notes,
          AppCopy.text('ui88971439'),
          () => controller.pickFiles(type: FileType.audio),
        ),
        (
          LucideIcons.file_text,
          AppCopy.text('ui8fcacbf2'),
          () => controller.pickFiles(
                type: FileType.custom,
                allowedExtensions: _docExtensions,
              ),
        ),
        if (CapabilityDetector.hasDirectoryPickerSupport())
          (
            LucideIcons.folder,
            AppCopy.text('ui542fed8a'),
            controller.pickFolder,
          ),
      ];

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<VoidCallback>(
      tooltip: AppCopy.text('uidd45c7bb'),
      onSelected: (pick) => pick(),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTokens.r16),
      ),
      itemBuilder: (context) => [
        for (final (icon, label, pick) in _entries())
          PopupMenuItem(
            value: pick,
            child: Row(children: [
              Icon(icon, size: 18, color: AppTokens.mutedTextFor(context)),
              const SizedBox(width: AppTokens.space12),
              Text(label),
            ]),
          ),
      ],
      // The menu button owns taps and focus; the visual is the app button.
      child: IgnorePointer(
        child: ExcludeFocus(
          child: AppButton(
            label: AppCopy.text('uidd45c7bb'),
            icon: LucideIcons.plus,
            variant: AppButtonVariant.secondary,
            size: AppButtonSize.sm,
            onTap: () {},
          ),
        ),
      ),
    );
  }
}
