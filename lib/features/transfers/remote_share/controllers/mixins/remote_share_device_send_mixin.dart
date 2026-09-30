part of '../remote_share_workflow.dart';

mixin _RemoteShareDeviceSendMixin
    on _RemoteShareStateMixin, _RemoteShareDirectTransferMixin {
  Future<void> sendFileToDevice(DeviceModel device) async {
    if (!_ensureAuthenticatedForSend()) return;
    final mode = sendMode.value;
    try {
      final result = await FilePicker.pickFiles();
      if (result.isEmpty) return;
      final files = await ShareableFile.fromPlatformFiles(result);
      await Zap.find<SmartTransferCoordinator>().sendToDevice(
        device,
        files,
        mode: mode,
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
