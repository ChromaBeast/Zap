import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/features/transfers/file_selection/widgets/add_files_zone.dart';
import 'package:zap/features/transfers/file_selection/widgets/category_chips_row.dart';
import 'package:zap/features/transfers/file_selection/widgets/file_selection_composer_summary.dart';
import 'package:zap/features/transfers/file_selection/widgets/selected_files_list.dart';
import 'package:zap/features/transfers/file_selection/widgets/transfer_action_buttons.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/shared/widgets/dialogs/app_confirm_dialog.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/zap_app_bar.dart';
import 'package:zap/core/widgets/zap_scaffold.dart';

class FileSelectionScreen extends ConsumerWidget {
  const FileSelectionScreen({super.key});

  Future<void> _closeSelectionScreen(
    BuildContext context,
    RemoteShareWorkflow controller,
  ) async {
    if (controller.selectedFiles.isEmpty) {
      Zap.back();
      return;
    }

    final discard = await Zap.dialog<bool>(
      AppConfirmDialog(
        titleText: 'Discard selected files?',
        contentText:
            'You have a transfer batch ready. Leaving now will remove the selected files.',
        primaryLabel: 'Discard',
        onPrimary: () => Zap.back<bool>(result: true),
        primaryDestructive: true,
        secondaryLabel: 'Keep Editing',
        onSecondary: () => Zap.back<bool>(result: false),
      ),
    );

    if (discard == true) {
      controller.clearSelectedFiles();
      if (context.mounted) {
        Zap.back();
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(remoteShareWorkflowProvider);
    return AppSignalBuilder(
      () => PopScope(
        canPop: controller.selectedFiles.isEmpty,
        onPopInvokedWithResult: (didPop, result) {
          if (didPop) return;
          _closeSelectionScreen(context, controller);
        },
        child: ZapScaffold(
          ambient: AmbientMode.none,
          padding: EdgeInsets.zero,
          bottomNavigationBar: TransferActionButtons(controller: controller),
          appBar: ZapAppBar(
            titleText: 'Select Files',
            showDivider: true,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => _closeSelectionScreen(context, controller),
            ),
          ),
          body: Column(
            children: [
              Expanded(
                child: Column(
                  children: [
                    CategoryChipsRow(controller: controller),
                    AddFilesZone(controller: controller),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: ZapTokens.space16,
                        vertical: ZapTokens.space8,
                      ),
                      child: FileSelectionComposerSummary(
                        controller: controller,
                      ),
                    ),
                    AppSignalBuilder(() {
                      final summary = controller.selectionDedupeSummary.value;
                      if (summary.skippedCount <= 0) {
                        return const SizedBox.shrink();
                      }
                      return Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: ZapTokens.space16,
                          vertical: ZapTokens.space8,
                        ),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(ZapTokens.space8),
                          decoration: BoxDecoration(
                            borderRadius:
                                BorderRadius.circular(ZapTokens.radiusSm),
                            color:
                                ZapTokens.signalAmber.withValues(alpha: 0.12),
                            border: Border.all(
                              color:
                                  ZapTokens.signalAmber.withValues(alpha: 0.22),
                            ),
                          ),
                          child: Text(
                            '${summary.skippedCount} duplicate file(s) were skipped.',
                            style: ZapTokens.bodyMd.copyWith(
                              color: ZapTokens.mutedTextFor(context),
                            ),
                          ),
                        ),
                      );
                    }),
                    SelectedFilesList(controller: controller),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
