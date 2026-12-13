import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/transfers/file_selection/models/file_selection_summary.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/shared/state/zap.dart';

/// Width at which Select files shows the desktop send panel.
const double fileSelectionWideBreakpoint = 840;

/// Wide right-hand panel: "3 files · 48 MB" and the send action, replacing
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
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              hasFiles ? summary.totalLabel : AppCopy.text('ui7c773c02'),
              style: AppTokens.titleLg.copyWith(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppTokens.textFor(context),
                fontFeatures: AppTokens.tabularNums,
              ),
            ),
            if (hasFiles) ...[
              const SizedBox(height: AppTokens.space16),
              AppButton(
                fullWidth: true,
                icon: LucideIcons.send,
                label: AppCopy.text('uif2d8afbf'),
                onTap: () => controller.showSendTargetPicker(
                  pickIfEmpty: false,
                  allowChangeFiles: false,
                ),
              ),
              const SizedBox(height: AppTokens.space8),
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
            ],
          ],
        );
      }),
    );
  }
}
