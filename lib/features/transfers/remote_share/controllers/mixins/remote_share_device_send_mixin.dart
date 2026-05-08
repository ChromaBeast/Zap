part of '../remote_share_workflow.dart';

mixin _RemoteShareDeviceSendMixin
    on _RemoteShareStateMixin, _RemoteShareDirectTransferMixin {
  Future<void> sendFileToDevice(DeviceModel device) async {
    if (!_ensureAuthenticatedForSend()) return;
    try {
      final result = await FilePicker.pickFiles(
          withReadStream: kIsWeb, allowMultiple: true);
      if (result == null) return;
      await AppResources.find<SmartTransferCoordinator>().sendToDevice(
        device,
        result.files.map(ShareableFile.fromPlatformFile).toList(),
      );
    } catch (e) {
      ErrorFeedbackMapper.showToast(
        e,
        fallbackTitle: 'Remote transfer failed',
        fallbackDetail: 'Check connection and target availability, then retry.',
      );
    }
  }
}
