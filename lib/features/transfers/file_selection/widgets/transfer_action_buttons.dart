import 'package:zap/l10n/app_copy.dart';
import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/features/transfers/file_selection/widgets/file_selection_composer_summary.dart';

class TransferActionButtons extends StatelessWidget {
  final RemoteShareWorkflow controller;

  const TransferActionButtons({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppTokens.space16),
      decoration: BoxDecoration(
        color: AppTokens.cardFor(context),
        border: Border(
          top: BorderSide(
            color: AppTokens.borderFor(context),
            width: 0.5,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: AppSignalBuilder(() {
          final summary = summarizeSelectedFiles(controller.selectedFiles);
          final canSend = summary.canSend;

          final primaryLabel = !summary.hasFiles
              ? 'Add files'
              : summary.hasInvalidFiles
                  ? 'Remove invalid files'
                  : 'Choose target';

          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                summary.hasFiles
                    ? AppCopy.text('uic4eeaa73', [
                        (summary.countLabel).toString(),
                        (summary.sizeLabel).toString()
                      ])
                    : AppCopy.text('uib27e438d'),
                style: AppTokens.titleMd.copyWith(
                  color: AppTokens.textFor(context),
                ),
              ),
              const SizedBox(height: AppTokens.space16),
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      label: primaryLabel,
                      variant: AppButtonVariant.primary,
                      onTap: !summary.hasFiles
                          ? () => controller.pickFilesForSend(
                                replaceSelection: true,
                                allowRecentSuggestions: false,
                              )
                          : summary.hasInvalidFiles
                              ? () => controller.selectedFiles
                                  .removeWhere(isInvalidSelectionFile)
                              : () => controller.showSendTargetPicker(
                                    pickIfEmpty: false,
                                    allowChangeFiles: false,
                                  ),
                    ),
                  ),
                  const SizedBox(width: AppTokens.space8),
                  AppIconButton(
                    tooltip: AppCopy.text('uiee6f9829'),
                    icon: LucideIcons.qr_code,
                    onTap: canSend ? () => Zap.toNamed(AppRoutes.scanQr) : null,
                  ),
                ],
              ),
            ],
          );
        }),
      ),
    );
  }
}
