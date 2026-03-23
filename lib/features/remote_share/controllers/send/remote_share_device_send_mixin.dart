part of '../remote_share_controller.dart';

mixin _RemoteShareDeviceSendMixin
    on _RemoteShareStateMixin, _RemoteShareDirectTransferMixin {
  Future<void> sendFileToDevice(DeviceModel device) async {
    try {
      final myUid = _authService.currentUser?.uid;
      if (myUid == null) {
        AppToast.error('You must be signed in to send files');
        return;
      }
      final result = await FilePicker.platform
          .pickFiles(withReadStream: kIsWeb, allowMultiple: true);
      if (result == null) return;
      for (final picked in result.files) {
        await _sendDirectFileToTarget(
          file: ShareableFile.fromPlatformFile(picked),
          targetUid: myUid,
          targetDeviceId: device.id,
          displayName: device.name,
          telemetryType: 'remote_device_send',
          preference: DirectTransferPreference.auto,
          sameLocalNetworkHint: _deviceService.isLikelySameLocalNetwork(device),
        );
      }
    } catch (e) {
      AppToast.error('Remote transfer failed', detail: e.toString());
    }
  }

  @override
  Future<void> _initiateTransfer(ShareableFile file, DeviceModel device) async {
    final myUid = _authService.currentUser?.uid;
    if (myUid == null) {
      AppToast.error('You must be signed in to send files');
      return;
    }
    await _sendDirectFileToTarget(
      file: file,
      targetUid: myUid,
      targetDeviceId: device.id,
      displayName: device.name,
      telemetryType: 'remote_device_send',
      preference: DirectTransferPreference.auto,
      sameLocalNetworkHint: _deviceService.isLikelySameLocalNetwork(device),
    );
  }
}
