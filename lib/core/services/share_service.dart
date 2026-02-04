import 'dart:async';
import 'package:get/get.dart';
import 'package:share_handler/share_handler.dart';
import 'package:unishare_app/core/routes/app_routes.dart';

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
        _handleSharedFiles(value);
      }
    });
  }

  void _handleSharedFiles(SharedMedia media) {
    Get.log("ShareService: Received shared media");

    // Navigate to remote share if not already there
    if (Get.currentRoute != AppRoutes.home) {
      Get.toNamed(AppRoutes.home);
    }
    Get.toNamed(AppRoutes.home);

    // Get RemoteShareController and trigger file selection
    // with the shared files
    Get.log(
        "ShareService: Passing ${media.attachments?.length ?? 0} files to RemoteShareController");
    // Note: You'll need to convert SharedMedia to PlatformFile format
    // This is a placeholder - implement conversion based on your needs
  }

  @override
  void onClose() {
    _intentSub?.cancel();
    super.onClose();
  }
}
