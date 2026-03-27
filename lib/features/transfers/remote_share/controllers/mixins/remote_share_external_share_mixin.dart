part of '../remote_share_controller.dart';

mixin _RemoteShareExternalShareMixin on _RemoteShareStateMixin {
  void onFilesShared(List<dynamic> files) {
    if (files.isEmpty) return;
    final platformFiles = <PlatformFile>[];
    final seenPaths = <String>{};
    for (final file in files) {
      final path = (file.path as String?)?.trim();
      if (path == null || path.isEmpty || !seenPaths.add(path)) {
        continue;
      }
      platformFiles.add(
        PlatformFile(
          name: path.split(Platform.pathSeparator).last,
          path: path,
          size: File(path).lengthSync(),
        ),
      );
    }
    if (platformFiles.isEmpty) return;

    final controller = this as RemoteShareController;
    controller.replaceSelectedPlatformFiles(platformFiles);
    unawaited(controller.showSendTargetPicker(
      pickIfEmpty: false,
      allowChangeFiles: true,
    ));
  }
}
