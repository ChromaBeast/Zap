import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/features/transfers/file_selection/widgets/add_files_zone.dart';
import 'package:unishare_app/features/transfers/file_selection/widgets/category_chips_row.dart';
import 'package:unishare_app/features/transfers/file_selection/widgets/file_selection_composer_summary.dart';
import 'package:unishare_app/features/transfers/file_selection/widgets/selected_files_list.dart';
import 'package:unishare_app/features/transfers/file_selection/widgets/transfer_action_buttons.dart';
import 'package:unishare_app/features/transfers/remote_share/controllers/remote_share_controller.dart';
import 'package:unishare_app/shared/widgets/surfaces/app_screen_background.dart';
import 'package:unishare_app/shared/widgets/surfaces/custom_app_bar.dart';

class FileSelectionScreen extends GetView<RemoteShareController> {
  const FileSelectionScreen({super.key});

  void _closeSelectionScreen() {
    controller.clearSelectedFiles();
    Get.back();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) return;
        controller.clearSelectedFiles();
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
                  onBack: _closeSelectionScreen,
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
    );
  }
}
