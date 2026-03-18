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
    for (final file in selectedFiles) {
      await localCtrl.sendToDevice(file, device);
    }
    AppToast.loading(
        'Sending ${selectedFiles.length} file(s) → ${device.name}');
    selectedFiles.clear();
  }

  @override
  Future<void> sendSelectedFilesToFriend(
      String targetUid, String friendName) async {
    final friendCtrl = Get.find<FriendShareController>();
    final files = List<PlatformFile>.from(selectedFiles);
    if (files.isEmpty) return;
    unawaited(
        friendCtrl.queueSendBatch(files, targetUid, friendName: friendName));
    selectedFiles.clear();
  }
}
