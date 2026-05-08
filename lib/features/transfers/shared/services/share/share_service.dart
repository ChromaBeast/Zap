import 'dart:async';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/app/routes/app_shell_navigation.dart';
import 'package:share_handler/share_handler.dart';
import 'package:zap/shared/widgets/feedback/app_toast.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';

import 'dart:io';

class ShareService extends AppResource {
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
        AppResources.log("ShareService: Received shared media from stream");
        _handleSharedFiles(value);
      },
      onError: (err) {
        AppResources.log("ShareService: sharedMediaStream error: $err");
      },
    );

    // Listen for shared files when app is closed (initial intent)
    handler.getInitialSharedMedia().then((
      SharedMedia? value,
    ) {
      if (value != null) {
        AppResources.log("ShareService: Received initial shared media");
        _handleSharedFiles(value);
      } else {
        AppResources.log("ShareService: No initial shared media found");
      }
    });
  }

  void _handleSharedFiles(SharedMedia media) {
    AppResources.log("ShareService: Received shared media");

    unawaited(ensureMainShellVisible());

    // Convert attachments to File objects, with intake validation.
    // RemoteShareWorkflow expects objects with a .path property.
    final files = <File>[];
    for (final att in media.attachments ?? []) {
      if (att == null) continue;
      final path = att.path;
      if (path.isEmpty) {
        AppResources.log('ShareService: Skipping attachment with empty path');
        continue;
      }
      final file = File(path);
      if (!file.existsSync()) {
        AppResources.log('ShareService: Skipping non-existent file at path: $path');
        continue;
      }
      files.add(file);
    }

    if (files.isEmpty) {
      AppResources.log("ShareService: No files found in shared media");
      return;
    }

    AppResources.log(
        "ShareService: Passing ${files.length} files to RemoteShareWorkflow");

    // Fix #6: retry with exponential backoff instead of silently dropping
    _dispatchFiles(files, attempt: 0);
  }

  void _dispatchFiles(List<File> files, {required int attempt}) {
    if (AppResources.isRegistered<RemoteShareWorkflow>()) {
      final controller = AppResources.find<RemoteShareWorkflow>();
      // Small delay to ensure UI is ready if we just navigated
      Future.delayed(const Duration(milliseconds: 500), () {
        controller.onFilesShared(files);
      });
    } else if (attempt < 5) {
      // Retry with exponential backoff (500ms, 1s, 2s, 4s, 8s)
      final delay = Duration(milliseconds: 500 * (1 << attempt));
      AppResources.log(
          'ShareService: controller not ready, retrying in ${delay.inMilliseconds}ms (attempt $attempt)');
      Future.delayed(delay, () => _dispatchFiles(files, attempt: attempt + 1));
    } else {
      AppResources.log(
          'ShareService: gave up waiting for RemoteShareWorkflow after $attempt retries');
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
