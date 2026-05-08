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
import 'package:zap/shared/widgets/surfaces/app_screen_background.dart';
import 'package:zap/shared/widgets/surfaces/custom_app_bar.dart';

class FileSelectionScreen extends ConsumerWidget {
  const FileSelectionScreen({super.key});

  Future<void> _closeSelectionScreen(
    BuildContext context,
    RemoteShareWorkflow controller,
  ) async {
    if (controller.selectedFiles.isEmpty) {
      AppResources.back();
      return;
    }

    final discard = await AppResources.dialog<bool>(
      AppConfirmDialog(
        titleText: 'Discard selected files?',
        contentText:
            'You have a transfer batch ready. Leaving now will remove the selected files.',
        primaryLabel: 'Discard',
        onPrimary: () => AppResources.back<bool>(result: true),
        primaryDestructive: true,
        secondaryLabel: 'Keep Editing',
        onSecondary: () => AppResources.back<bool>(result: false),
      ),
    );

    if (discard == true) {
      controller.clearSelectedFiles();
      if (context.mounted) {
        AppResources.back();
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
        child: Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          bottomNavigationBar: SafeArea(
            top: false,
            child: TransferActionButtons(controller: controller),
          ),
          body: AppScreenBackground(
            child: SafeArea(
              child: Column(
                children: [
                  CustomAppBar(
                    title: 'Select Files',
                    implyLeading: true,
                    onBack: () => _closeSelectionScreen(context, controller),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        CategoryChipsRow(controller: controller),
                        AddFilesZone(controller: controller),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 2, 20, 8),
                          child: FileSelectionComposerSummary(
                            controller: controller,
                          ),
                        ),
                        AppSignalBuilder(() {
                          final summary =
                              controller.selectionDedupeSummary.value;
                          if (summary.skippedCount <= 0) {
                            return const SizedBox.shrink();
                          }
                          return Padding(
                            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                color: Theme.of(context)
                                    .colorScheme
                                    .surfaceContainerHighest
                                    .withValues(alpha: 0.55),
                              ),
                              child: Text(
                                '${summary.skippedCount} duplicate file(s) were skipped.',
                                style: Theme.of(context).textTheme.bodySmall,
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
        ),
      ),
    );
  }
}
