import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_button.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/l10n/app_copy.dart';
import 'package:zap/shared/state/zap.dart';

/// "Scanning folder… N files" row with Cancel, shown while a picked folder is
/// being enumerated. Renders nothing when no scan is running.
class FolderScanIndicator extends StatelessWidget {
  const FolderScanIndicator({super.key, required this.controller});

  final RemoteShareWorkflow controller;

  @override
  Widget build(BuildContext context) {
    return AppSignalBuilder(() {
      final scan = controller.folderScanState.value;
      if (!scan.isScanning) return const SizedBox.shrink();
      return Padding(
        padding: const EdgeInsets.fromLTRB(
          AppTokens.space16,
          AppTokens.space8,
          AppTokens.space16,
          0,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppTokens.cardFor(context),
            borderRadius: BorderRadius.circular(AppTokens.r20),
            border: Border.all(color: AppTokens.subtleBorderFor(context)),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTokens.space16,
              vertical: AppTokens.space8,
            ),
            child: Row(
              children: [
                SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppTokens.accentFor(context),
                  ),
                ),
                const SizedBox(width: AppTokens.space12),
                Expanded(
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      AppCopy.text('ui7a2e4b90', [scan.filesFound.toString()]),
                      style: AppTokens.bodyMd
                          .copyWith(color: AppTokens.textFor(context)),
                    ),
                  ),
                ),
                AppButton(
                  label: AppCopy.text('ui35afca3b'),
                  variant: AppButtonVariant.ghost,
                  size: AppButtonSize.sm,
                  onTap: controller.cancelFolderScan,
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
}
