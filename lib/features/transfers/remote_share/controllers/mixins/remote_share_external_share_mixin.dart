part of '../remote_share_workflow.dart';

mixin _RemoteShareExternalShareMixin on _RemoteShareStateMixin {
  void onFilesShared(List<dynamic> files) {
    if (files.isEmpty) return;
    final shareableFiles = <ShareableFile>[];
    final seenPaths = <String>{};
    for (final file in files) {
      final path = (file.path as String?)?.trim();
      if (path == null || path.isEmpty || !seenPaths.add(path)) {
        continue;
      }
      shareableFiles.add(
        ShareableFile(
          name: path.split(Platform.pathSeparator).last,
          path: path,
          size: File(path).lengthSync(),
        ),
      );
    }
    if (shareableFiles.isEmpty) return;

    final controller = this as RemoteShareWorkflow;
    controller.replaceSelectedFiles(shareableFiles);
    unawaited(controller.showSendTargetPicker(
      pickIfEmpty: false,
      allowChangeFiles: true,
    ));
  }
}
