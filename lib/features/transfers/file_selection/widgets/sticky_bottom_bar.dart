import 'package:zap/l10n/app_copy.dart';
import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/features/transfers/file_selection/widgets/file_selection_composer_summary.dart';
import 'package:zap/shared/state/zap.dart';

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
          padding: const EdgeInsets.all(AppTokens.space16),
          child: AppSignalBuilder(() {
            final summary = summarizeSelectedFiles(controller.selectedFiles);
            final hasFiles = summary.hasFiles;

            final card = AppCard(
              borderRadius: AppTokens.r20,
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
                            : AppCopy.text('ui13d0aec'),
                        style: AppTokens.body.copyWith(
                          color: AppTokens.textFor(context),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppTokens.space12),
                  AppButton(
                    variant: AppButtonVariant.primary,
                    fullWidth: true,
                    label: hasFiles
                        ? AppCopy.text('uib7b36609')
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
                  if (hasFiles) ...[
                    const SizedBox(height: AppTokens.space8),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        controller.clearSelectedFiles();
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        child: Text(
                          AppCopy.text('ui1e706c21'),
                          style: AppTokens.bodyMd.copyWith(
                            color: AppTokens.signalRose,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            );

            return Align(
              alignment: Alignment.topCenter,
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: card,
              ),
            );
          }),
        ),
      ),
    );
  }
}
