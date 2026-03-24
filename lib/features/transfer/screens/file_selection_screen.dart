import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/core/widgets/surfaces/app_screen_background.dart';
import 'package:unishare_app/core/widgets/surfaces/custom_app_bar.dart';
import 'package:unishare_app/features/remote_share/controllers/remote_share_controller.dart';
import 'package:unishare_app/features/transfer/widgets/category_chips_row.dart';
import 'package:unishare_app/features/transfer/widgets/add_files_zone.dart';
import 'package:unishare_app/features/transfer/widgets/selected_files_list.dart';
import 'package:unishare_app/features/transfer/widgets/transfer_action_buttons.dart';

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
        appBar: CustomAppBar(
          title: 'Select Files',
          implyLeading: true,
          onBack: _closeSelectionScreen,
        ),
        body: AppScreenBackground(
          child: Stack(
            children: [
              Column(
                children: [
                  CategoryChipsRow(controller: controller),
                  AddFilesZone(controller: controller),
                  SelectedFilesList(controller: controller),
                  const SizedBox(height: 120),
                ],
              ),
              TransferActionButtons(controller: controller),
            ],
          ),
        ),
      ),
    );
  }
}
