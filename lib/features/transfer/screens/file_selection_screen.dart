import 'package:flutter/material.dart';
import 'package:get/get.dart';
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
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back,
                color: Theme.of(context).colorScheme.onSurface),
            onPressed: _closeSelectionScreen,
          ),
          title: Text(
            'Select Files',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
        ),
        body: Stack(
          children: [
            Column(
              children: [
                CategoryChipsRow(controller: controller),
                AddFilesZone(controller: controller),
                SelectedFilesList(controller: controller),
                const SizedBox(height: 100), // Spacing for floating button
              ],
            ),
            TransferActionButtons(controller: controller),
          ],
        ),
      ),
    );
  }
}
