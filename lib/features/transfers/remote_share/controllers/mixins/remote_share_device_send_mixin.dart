part of '../remote_share_controller.dart';

mixin _RemoteShareDeviceSendMixin
    on _RemoteShareStateMixin, _RemoteShareDirectTransferMixin {
  Future<void> sendFileToDevice(DeviceModel device) async {
    try {
      final result = await FilePicker.platform
          .pickFiles(withReadStream: kIsWeb, allowMultiple: true);
      if (result == null) return;
      await Get.find<SmartTransferCoordinator>().sendToDevice(
        device,
        result.files.map(ShareableFile.fromPlatformFile).toList(),
      );
    } catch (e) {
      AppToast.error('Remote transfer failed', detail: e.toString());
    }
  }
}
