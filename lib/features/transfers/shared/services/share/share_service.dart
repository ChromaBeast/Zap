import 'dart:async';
import 'package:get/get.dart';
import 'package:share_handler/share_handler.dart';
import 'package:unishare_app/app/routes/app_routes.dart';
import 'package:unishare_app/shared/widgets/feedback/app_toast.dart';
import 'package:unishare_app/features/transfers/remote_share/controllers/remote_share_controller.dart';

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
    if (Get.currentRoute != AppRoutes.navigation) {
      Get.offAllNamed(AppRoutes.navigation);
    }

    // Convert attachments to File objects, with intake validation.
    // RemoteShareController expects objects with a .path property.
    final files = <File>[];
    for (final att in media.attachments ?? []) {
      if (att == null) continue;
      final path = att.path;
      if (path.isEmpty) {
        Get.log('ShareService: Skipping attachment with empty path');
        continue;
      }
      final file = File(path);
      if (!file.existsSync()) {
        Get.log('ShareService: Skipping non-existent file at path: $path');
        continue;
      }
      files.add(file);
    }

    if (files.isEmpty) {
      Get.log("ShareService: No files found in shared media");
      return;
    }

    Get.log(
        "ShareService: Passing ${files.length} files to RemoteShareController");

    // Fix #6: retry with exponential backoff instead of silently dropping
    _dispatchFiles(files, attempt: 0);
  }

  void _dispatchFiles(List<File> files, {required int attempt}) {
    if (Get.isRegistered<RemoteShareController>()) {
      final controller = Get.find<RemoteShareController>();
      // Small delay to ensure UI is ready if we just navigated
      Future.delayed(const Duration(milliseconds: 500), () {
        controller.onFilesShared(files);
      });
    } else if (attempt < 5) {
      // Retry with exponential backoff (500ms, 1s, 2s, 4s, 8s)
      final delay = Duration(milliseconds: 500 * (1 << attempt));
      Get.log(
          'ShareService: controller not ready, retrying in ${delay.inMilliseconds}ms (attempt $attempt)');
      Future.delayed(delay, () => _dispatchFiles(files, attempt: attempt + 1));
    } else {
      Get.log(
          'ShareService: gave up waiting for RemoteShareController after $attempt retries');
      AppToast.info(
          'Could not open the app in time. Please try sharing again.');
    }
  }

  @override
  void onClose() {
    _intentSub?.cancel();
    super.onClose();
  }
}
