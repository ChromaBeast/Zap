part of '../remote_share_controller.dart';

mixin _RemoteSharePickerMixin
    on
        _RemoteShareStateMixin,
        _RemoteShareFriendSendMixin,
        _RemoteShareDeviceSendMixin {
  Future<void> pickFiles(
      {FileType type = FileType.any, List<String>? allowedExtensions}) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: type,
        allowedExtensions: type == FileType.custom ? allowedExtensions : null,
        withReadStream: kIsWeb,
        allowMultiple: true,
      );
      if (result != null) selectedFiles.addAll(result.files);
    } catch (e) {
      AppToast.error('Failed to pick files', detail: e.toString());
    }
  }

  void removeSelectedFile(PlatformFile file) => selectedFiles.remove(file);

  @override
  Future<void> sendSelectedFilesToDevice(DeviceModel device) async {
    final localCtrl = Get.find<LocalShareController>();
    final files = List<PlatformFile>.from(selectedFiles);
    if (files.isEmpty) return;

    selectedFiles.clear();
    if (Get.currentRoute == AppRoutes.fileSelection) {
      Get.back();
    }

    unawaited(() async {
      for (final file in files) {
        await localCtrl.sendToDevice(file, device);
      }
    }());

    AppToast.success(
      'Transfer started',
      detail: '${files.length} file(s) queued for ${device.name}.',
    );
  }

  @override
  Future<void> sendSelectedFilesToFriend(
      String targetUid, String friendName) async {
    final friendCtrl = Get.find<FriendShareController>();
    final files = List<PlatformFile>.from(selectedFiles);
    if (files.isEmpty) return;

    selectedFiles.clear();
    if (Get.currentRoute == AppRoutes.fileSelection) {
      Get.back();
    }

    unawaited(
        friendCtrl.queueSendBatch(files, targetUid, friendName: friendName));

    AppToast.success(
      'Transfer started',
      detail: '${files.length} file(s) queued for $friendName.',
    );
  }
}
