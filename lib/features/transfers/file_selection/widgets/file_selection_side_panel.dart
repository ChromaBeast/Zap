import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/theme/desktop_platform.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/transfers/file_selection/widgets/file_selection_composer_summary.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/shared/state/zap.dart';

/// Width at which Select files shows the desktop send panel.
const double fileSelectionWideBreakpoint = 840;

/// Desktop right-hand panel: summary metrics and the send action, replacing
/// the mobile sticky footer.
class FileSelectionSidePanel extends StatelessWidget {
  const FileSelectionSidePanel({super.key, required this.controller});

  final RemoteShareWorkflow controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 360,
      margin: const EdgeInsets.fromLTRB(
          0, AppTokens.space8, AppTokens.space24, AppTokens.space24),
      padding: const EdgeInsets.all(AppTokens.space16),
      decoration: BoxDecoration(
        color: AppTokens.cardFor(context),
        borderRadius: BorderRadius.circular(AppTokens.r20),
        border: Border.all(color: AppTokens.subtleBorderFor(context)),
      ),
      child: AppSignalBuilder(() {
        final summary = summarizeSelectedFiles(controller.selectedFiles);
        final hasFiles = summary.hasFiles;
        return ListView(
          padding: EdgeInsets.zero,
          children: [
            Text(
              fileSelectionStageLabel(summary),
              style: AppTokens.titleLg.copyWith(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppTokens.textFor(context),
              ),
            ),
            const SizedBox(height: AppTokens.space4),
            Text(
              fileSelectionMessage(summary),
              style: AppTokens.bodyMd.copyWith(
                fontSize: 13,
                color: AppTokens.mutedTextFor(context),
              ),
            ),
            const SizedBox(height: AppTokens.space12),
            FileSelectionComposerSummary(controller: controller),
            const SizedBox(height: AppTokens.space20),
            if (hasFiles)
              TextButton(
                onPressed: controller.discardSelectionWithUndo,
                child: Text(
                  AppCopy.text('ui1e706c21'),
                  style: AppTokens.bodyMd.copyWith(
                    color: AppTokens.dangerFor(context),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            const SizedBox(height: AppTokens.space8),
            // Desktop: the drop zone already offers Add files while empty.
            if (hasFiles || !isDesktopTarget)
              AppButton(
                fullWidth: true,
                icon: hasFiles ? LucideIcons.send : LucideIcons.plus,
                label: hasFiles
                    ? AppCopy.text('uif2d8afbf')
                    : AppCopy.text('uidd45c7bb'),
                onTap: hasFiles
                    ? () => controller.showSendTargetPicker(
                          pickIfEmpty: false,
                          allowChangeFiles: false,
                        )
                    : () => controller.pickFilesForSend(
                          replaceSelection: true,
                          allowRecentSuggestions: false,
                        ),
              ),
          ],
        );
      }),
    );
  }
}
