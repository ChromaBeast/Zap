import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/theme/desktop_platform.dart';
import 'package:zap/core/widgets/app_button.dart';
import 'package:zap/features/transfers/file_selection/widgets/dashed_drop_border.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/shared/utils/capability_detector.dart';

/// Opens the native picker. On desktop the Select files screen around it
/// accepts OS file drops, so the copy says so.
class AddFilesZone extends StatelessWidget {
  const AddFilesZone({super.key, required this.controller});
  final RemoteShareWorkflow controller;

  @override
  Widget build(BuildContext context) {
    final tint = AppTokens.signalBlue
        .withValues(alpha: AppTokens.isDark(context) ? 0.12 : 0.10);
    void pickAny() => controller.pickFiles(type: FileType.any);
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTokens.space16,
        vertical: AppTokens.space8,
      ),
      child: CustomPaint(
        foregroundPainter: DashedDropBorder(
          color: AppTokens.progressFor(context),
          radius: AppTokens.r20,
        ),
        child: Material(
          color: tint,
          borderRadius: BorderRadius.circular(AppTokens.r20),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: pickAny,
            focusColor: AppTokens.signalBlue.withValues(alpha: 0.16),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppTokens.space20,
                28,
                AppTokens.space20,
                28,
              ),
              child: SizedBox(
                width: double.infinity,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: AppTokens.brandFill,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(LucideIcons.upload,
                          size: 24, color: Colors.white),
                    ),
                    const SizedBox(height: AppTokens.space16),
                    Text(AppCopy.text('ui138f40b0'),
                        style: AppTokens.titleLg.copyWith(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: AppTokens.textFor(context),
                        )),
                    const SizedBox(height: AppTokens.space8),
                    Text(
                      AppCopy.text(isDesktopTarget
                          ? 'uiBrowseOrDropFiles'
                          : 'ui43efba47'),
                      textAlign: TextAlign.center,
                      style: AppTokens.bodyMd.copyWith(
                        color: AppTokens.mutedTextFor(context),
                      ),
                    ),
                    const SizedBox(height: AppTokens.space16),
                    _AddFilesActions(
                      pickAny: pickAny,
                      controller: controller,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AddFilesActions extends StatelessWidget {
  const _AddFilesActions({
    required this.pickAny,
    required this.controller,
  });

  final void Function() pickAny;
  final RemoteShareWorkflow controller;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: AppTokens.space8,
      runSpacing: AppTokens.space8,
      children: [
        AppButton(
          label: AppCopy.text('uidd45c7bb'),
          icon: LucideIcons.plus,
          size: AppButtonSize.sm,
          onTap: pickAny,
        ),
        if (CapabilityDetector.hasDirectoryPickerSupport())
          AppButton(
            label: AppCopy.text('ui542fed8a'),
            icon: LucideIcons.folder,
            variant: AppButtonVariant.secondary,
            size: AppButtonSize.sm,
            onTap: controller.pickFolder,
          ),
      ],
    );
  }
}
