import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/zap_button.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/features/transfers/file_selection/widgets/file_selection_composer_summary.dart';

class TransferActionButtons extends StatelessWidget {
  final RemoteShareWorkflow controller;

  const TransferActionButtons({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(ZapTokens.space16),
      decoration: BoxDecoration(
        color: ZapTokens.cardFor(context),
        border: Border(
          top: BorderSide(
            color: ZapTokens.borderFor(context),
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
              ? 'Add Files'
              : summary.hasInvalidFiles
                  ? 'Remove Invalid Files'
                  : 'Choose Target';

          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                summary.hasFiles
                    ? '${summary.countLabel} ready | ${summary.sizeLabel}'
                    : 'Pick files first, then choose a target.',
                style: ZapTokens.titleMd.copyWith(
                  color: ZapTokens.textFor(context),
                ),
              ),
              const SizedBox(height: ZapTokens.space16),
              Row(
                children: [
                  Expanded(
                    child: ZapButton(
                      label: primaryLabel,
                      variant: ZapButtonVariant.primary,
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
                  const SizedBox(width: ZapTokens.space8),
                  IconButton(
                    icon: const Icon(LucideIcons.qr_code),
                    onPressed:
                        canSend ? () => Zap.toNamed(AppRoutes.scanQr) : null,
                    style: IconButton.styleFrom(
                      backgroundColor: ZapTokens.elevatedFor(context),
                      foregroundColor: ZapTokens.textFor(context),
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(ZapTokens.radiusFull),
                      ),
                    ),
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
