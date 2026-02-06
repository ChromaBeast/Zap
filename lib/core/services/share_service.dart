import 'dart:async';
import 'package:get/get.dart';
import 'package:share_handler/share_handler.dart';
import 'package:unishare_app/core/routes/app_routes.dart';
import 'package:unishare_app/features/remote_share/controllers/remote_share_controller.dart';

import 'dart:io';

class ShareService extends GetxService {
  StreamSubscription? _intentSub;

  @override
  void onInit() {
    super.onInit();

    // Feature only supported on Android/iOS for now
    if (!Platform.isAndroid && !Platform.isIOS) return;

    // Listen for shared files while app is running
    final handler = ShareHandler.instance;
    _intentSub = handler.sharedMediaStream.listen(
      (SharedMedia value) {
        Get.log("ShareService: Received shared media from stream");
        _handleSharedFiles(value);
      },
      onError: (err) {
        Get.log("ShareService: sharedMediaStream error: $err");
      },
    );



    // Listen for shared files when app is closed (initial intent)
    handler.getInitialSharedMedia().then((
      SharedMedia? value,
    ) {
      if (value != null) {
        Get.log("ShareService: Received initial shared media");
        _handleSharedFiles(value);
      } else {
        Get.log("ShareService: No initial shared media found");
      }
    });
  }

  void _handleSharedFiles(SharedMedia media) {
    Get.log("ShareService: Received shared media");

    // Navigate to remote share if not already there
    if (Get.currentRoute != AppRoutes.home) {
      Get.offAllNamed(AppRoutes.home);
    }
   
    // Convert attachments to File objects
    // RemoteShareController expects objects with a .path property
    final files =
        media.attachments?.where((att) => att != null).map((attachment) {
              return File(attachment!.path);
            }).toList() ??
            [];

    if (files.isEmpty) {
      Get.log("ShareService: No files found in shared media");
      return;
    }

    // Get RemoteShareController and trigger file selection
    Get.log(
        "ShareService: Passing ${files.length} files to RemoteShareController");

    // Ensure controller is available before calling
    if (Get.isRegistered<RemoteShareController>()) {
      final controller = Get.find<RemoteShareController>();
      // Small delay to ensure UI is ready if we just navigated
      Future.delayed(const Duration(milliseconds: 500), () {
        controller.onFilesShared(files);
      });
    } else {
      // If controller isn't ready, wait a bit or navigate again to ensure binding
      Get.log("ShareService: RemoteShareController not found!");
      // In a real scenario, might need to wait for binding
    }
  }

  @override
  void onClose() {
    _intentSub?.cancel();
    super.onClose();
  }
}
