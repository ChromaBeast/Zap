import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/features/transfers/file_selection/widgets/add_files_zone.dart';
import 'package:unishare_app/features/transfers/file_selection/widgets/category_chips_row.dart';
import 'package:unishare_app/features/transfers/file_selection/widgets/file_selection_composer_summary.dart';
import 'package:unishare_app/features/transfers/file_selection/widgets/selected_files_list.dart';
import 'package:unishare_app/features/transfers/file_selection/widgets/transfer_action_buttons.dart';
import 'package:unishare_app/features/transfers/remote_share/controllers/remote_share_controller.dart';
import 'package:unishare_app/shared/widgets/dialogs/app_confirm_dialog.dart';
import 'package:unishare_app/shared/widgets/surfaces/app_screen_background.dart';
import 'package:unishare_app/shared/widgets/surfaces/custom_app_bar.dart';

class FileSelectionScreen extends GetView<RemoteShareController> {
  const FileSelectionScreen({super.key});

  Future<void> _closeSelectionScreen(BuildContext context) async {
    if (controller.selectedFiles.isEmpty) {
      Get.back();
      return;
    }

    final discard = await Get.dialog<bool>(
      AppConfirmDialog(
        titleText: 'Discard selected files?',
        contentText:
            'You have a transfer batch ready. Leaving now will remove the selected files.',
        primaryLabel: 'Discard',
        onPrimary: () => Get.back<bool>(result: true),
        primaryDestructive: true,
        secondaryLabel: 'Keep Editing',
        onSecondary: () => Get.back<bool>(result: false),
      ),
    );

    if (discard == true) {
      controller.clearSelectedFiles();
      if (context.mounted) {
        Get.back();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => PopScope(
        canPop: controller.selectedFiles.isEmpty,
        onPopInvokedWithResult: (didPop, result) {
          if (didPop) return;
          _closeSelectionScreen(context);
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
                    onBack: () => _closeSelectionScreen(context),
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
