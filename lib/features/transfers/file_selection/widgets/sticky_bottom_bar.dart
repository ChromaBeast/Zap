import 'package:flutter/material.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/features/transfers/file_selection/widgets/file_selection_composer_summary.dart';
import 'package:zap/shared/state/app_runtime.dart';

class StickyBottomBar extends StatelessWidget {
  final RemoteShareWorkflow controller;

  const StickyBottomBar({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(ZapTokens.space16),
          child: AppSignalBuilder(() {
            final summary = summarizeSelectedFiles(controller.selectedFiles);
            final hasFiles = summary.hasFiles;

            return ZapCard(
              borderRadius: ZapTokens.r20,
              elevated: true,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        hasFiles
                            ? '${summary.countLabel} · ${summary.sizeLabel}'
                            : '0 files · 0 KB',
                        style: ZapTokens.body.copyWith(
                          color: ZapTokens.textFor(context),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: ZapTokens.space12),
                  ZapButton(
                    variant: ZapButtonVariant.primary,
                    fullWidth: true,
                    label: hasFiles ? 'Choose Target' : 'Add Files',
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
                  if (hasFiles) ...[
                    const SizedBox(height: ZapTokens.space8),
                    GestureDetector(
                      onTap: () {
                        controller.clearSelectedFiles();
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Text(
                          'Discard',
                          style: ZapTokens.bodyMd.copyWith(
                            color: ZapTokens.signalRose,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            );
          }),
        ),
      ),
    );
  }
}
